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

def call(method, path, body=None, ok_conflict=True):
    req = urllib.request.Request(EP + path, method=method, headers=H,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        txt = e.read().decode()
        if e.code == 409 and ok_conflict:
            return {"conflict": True}
        print("ERROR", e.code, path, txt); sys.exit(1)

if not DB_ENV:  # free plan allows 1 database: when an id is given we reuse that one
    call("POST", "/tablesdb", {"databaseId": DB, "name": "Ehtemadat"})
else:
    print("using existing database:", DB)

def ensure_table(tid, name, perms, row_security, strings, bools=(), floats=(), indexes=()):
    call("POST", f"/tablesdb/{DB}/tables", {"tableId": tid, "name": name,
         "rowSecurity": row_security, "permissions": perms})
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
ensure_table("approvals", "Approvals", ['read("any")'], False,
    [("category",100,False),("company",300,False),("brand",300,False),("products",2000,False),
     ("expiry",10,False),("notes",500,False),("phones",40,True)], bools=["renewing"])

# 2) distributors: any signed-in user can create a row; row permissions decide who reads
ensure_table("distributors", "Distributors", ['create("users")'], True,
    [("owner_id",50,False),("name",200,False),("phones",40,True),("address",300,False),
     ("governorates",40,True),("brands",100,True),("notes",500,False),("status",20,False)],
    floats=["lat","lng"],
    indexes=[("idx_owner", ["owner_id"]), ("idx_status", ["status"])])

data = json.load(open(os.path.join(os.path.dirname(__file__), "..", "assets", "data", "approvals.json"), encoding="utf-8"))
docp = f"/tablesdb/{DB}/tables/approvals/rows"
for d in data:
    doc = {k: d[k] for k in ("category","company","brand","products","expiry","notes","phones","renewing")}
    r = call("POST", docp, {"rowId": str(d["id"]), "data": doc})
    if r.get("conflict"):
        call("PATCH", f"{docp}/{d['id']}", {"data": doc})
print(f"done: {len(data)} approvals")
