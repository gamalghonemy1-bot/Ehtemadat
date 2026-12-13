"""Create the Appwrite tables and import assets/data/approvals.json.
Env: APPWRITE_ENDPOINT, APPWRITE_PROJECT_ID, APPWRITE_API_KEY, APPWRITE_DATABASE_ID (optional)
Safe to re-run (existing items are kept / updated)."""
import json, os, sys, time, urllib.request, urllib.error

EP = os.environ["APPWRITE_ENDPOINT"].strip().rstrip("/")
PID = os.environ["APPWRITE_PROJECT_ID"].strip()
KEY = os.environ["APPWRITE_API_KEY"].strip()
if not KEY:
    print("API KEY IS EMPTY: the APPWRITE_API_KEY secret has no value (or only spaces).")
    sys.exit(1)
print("endpoint:", EP, "| project id length:", len(PID), "| api key length:", len(KEY))
H = {"X-Appwrite-Project": PID, "X-Appwrite-Key": KEY, "Content-Type": "application/json"}
DB_ENV = os.environ.get("APPWRITE_DATABASE_ID", "").strip()
DB = DB_ENV or "ehtemadat"

def call(method, path, body=None, ok_conflict=True, fatal=True):
    req = urllib.request.Request(EP + path, method=method, headers=H,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        txt = e.read().decode()
        if e.code == 409 and ok_conflict:
            return {"conflict": True}
        if not fatal:
            print("WARNING", e.code, path, txt)
            return {"failed": True}
        print("ERROR", e.code, path, txt); sys.exit(1)

if not DB_ENV:  # free plan allows 1 database: when an id is given we reuse that one
    call("POST", "/tablesdb", {"databaseId": DB, "name": "Ehtemadat"})
else:
    print("using existing database:", DB)

def ensure_table(tid, name, perms, row_security, strings, bools=(), floats=(), indexes=()):
    call("POST", f"/tablesdb/{DB}/tables", {"tableId": tid, "name": name,
         "rowSecurity": row_security, "permissions": perms})
    # always (re)apply permissions so re-running the seed fixes existing tables
    call("PUT", f"/tablesdb/{DB}/tables/{tid}", {"name": name, "permissions": perms,
         "rowSecurity": row_security, "enabled": True})
    base = f"/tablesdb/{DB}/tables/{tid}/columns"
    for key, size, arr in strings:
        call("POST", base + "/string", {"key": key, "size": size, "required": False, "array": arr})
    for key in bools:
        call("POST", base + "/boolean", {"key": key, "required": False})
    for key in floats:
        call("POST", base + "/float", {"key": key, "required": False})
    expected = len(strings) + len(bools) + len(floats)
    print(f"[{tid}] waiting for {expected} columns...")
    for _ in range(40):
        cols = call("GET", base)["columns"]
        if len(cols) >= expected and all(c["status"] == "available" for c in cols):
            break
        time.sleep(3)
    for key, cols_ in indexes:
        call("POST", f"/tablesdb/{DB}/tables/{tid}/indexes", {"key": key, "type": "key", "columns": cols_})

# 1) approvals: public read, written only by the seed / admin
ensure_table("approvals", "Approvals",
    ['read("any")', 'create("label:admin")', 'update("label:admin")', 'delete("label:admin")'], False,
    [("category",100,False),("company",300,False),("brand",300,False),("products",2000,False),
     ("expiry",10,False),("notes",500,False),("phones",40,True),("image_id",50,False)], bools=["renewing"])

# 2) distributors (private): any signed-in user can create a row; the owner sees only own rows;
#    admins (label "admin") get table-level access to all rows.
ADMIN = ['read("label:admin")', 'update("label:admin")', 'delete("label:admin")']
DIST_COLS = [("owner_id",50,False),("name",200,False),("phones",40,True),("address",300,False),
             ("governorates",40,True),("brands",100,True),("notes",500,False)]
ensure_table("distributors", "Distributors", ['create("users")'] + ADMIN, True,
    DIST_COLS + [("status",20,False)], floats=["lat","lng"],
    indexes=[("idx_owner", ["owner_id"]), ("idx_status", ["status"])])

# 3) distributors_public: approved copies, readable by everyone, managed only by admins
ensure_table("distributors_public", "Distributors public",
    ['read("any")', 'create("label:admin")', 'update("label:admin")', 'delete("label:admin")'], False,
    DIST_COLS, floats=["lat","lng"])

# 4) prices: any signed-in user can add a line; each line is publicly readable but only
#    shown in the app next to a published distributor owned by the same user (owner_id match).
ensure_table("prices", "Prices",
    ['create("users")'] + ADMIN, True,
    [("owner_id",50,False),("approval_id",50,False),("item",300,False),("unit",40,False),("notes",300,False)],
    floats=["price"],
    indexes=[("idx_owner", ["owner_id"]), ("idx_approval", ["approval_id"])])

# 6) supplier submissions (new/updated approvals with a proof document) - reviewed by admin
ensure_table("submissions", "Submissions", ['create("users")'] + ADMIN, True,
    [("owner_id",50,False),("company",300,False),("brand",300,False),("category",100,False),("products",2000,False),
     ("expiry",10,False),("notes",500,False),("phones",40,True),("doc_id",50,False),("status",20,False),
     ("admin_note",300,False),("approval_id",50,False)], bools=["renewing"],
    indexes=[("idx_owner", ["owner_id"]), ("idx_status", ["status"])])

# 7) ads shown in the app (public read, admin managed)
ensure_table("ads", "Ads",
    ['read("any")', 'create("label:admin")', 'update("label:admin")', 'delete("label:admin")'], False,
    [("title",200,False),("image_id",50,False),("link",500,False),("company",200,False),
     ("status",20,False),("starts_at",10,False),("ends_at",10,False)])

# 8) subscriptions: payment requests (user creates, admin reviews) and subscriptions (admin only writes)
ensure_table("payment_requests", "Payment requests", ['create("users")'] + ADMIN, True,
    [("owner_id",50,False),("receipt_id",50,False),("note",300,False),("status",20,False)], floats=["amount"],
    indexes=[("idx_owner", ["owner_id"]), ("idx_status", ["status"])])
ensure_table("subscriptions", "Subscriptions",
    ['read("users")', 'create("label:admin")', 'update("label:admin")', 'delete("label:admin")'], False,
    [("owner_id",50,False),("ends_at",10,False),("plan",20,False)])

# 5) storage bucket for product images (public read, admin write). Non-fatal if the key lacks storage scopes.
BUCKET = {"name": "Product images",
          "permissions": ['read("any")', 'create("label:admin")', 'update("label:admin")', 'delete("label:admin")'],
          "fileSecurity": False, "enabled": True, "maximumFileSize": 5242880,
          "allowedFileExtensions": ["jpg", "jpeg", "png", "webp"]}
call("POST", "/storage/buckets", dict(BUCKET, bucketId="product-images"), fatal=False)
call("PUT", "/storage/buckets/product-images", BUCKET, fatal=False)

# private buckets: users upload their own files (visible to the owner + admins)
PRIVATE = {"permissions": ['create("users")', 'read("label:admin")', 'delete("label:admin")'],
           "fileSecurity": True, "enabled": True, "maximumFileSize": 5242880,
           "allowedFileExtensions": ["jpg", "jpeg", "png", "webp", "pdf"]}
for bid, bname in (("documents", "Approval documents"), ("receipts", "Payment receipts")):
    call("POST", "/storage/buckets", dict(PRIVATE, bucketId=bid, name=bname), fatal=False)
    call("PUT", f"/storage/buckets/{bid}", dict(PRIVATE, name=bname), fatal=False)

data = json.load(open(os.path.join(os.path.dirname(__file__), "..", "assets", "data", "approvals.json"), encoding="utf-8"))
docp = f"/tablesdb/{DB}/tables/approvals/rows"
for d in data:
    doc = {k: d[k] for k in ("category","company","brand","products","expiry","notes","phones","renewing")}
    r = call("POST", docp, {"rowId": str(d["id"]), "data": doc})
    if r.get("conflict"):
        call("PATCH", f"{docp}/{d['id']}", {"data": doc})
print(f"done: {len(data)} approvals")
