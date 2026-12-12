"""Create the Appwrite database/collection and import assets/data/approvals.json.
Env: APPWRITE_ENDPOINT, APPWRITE_PROJECT_ID, APPWRITE_API_KEY
Safe to re-run (existing items are updated)."""
import json, os, sys, time, urllib.request, urllib.error

EP = os.environ["APPWRITE_ENDPOINT"].strip().rstrip("/")
PID = os.environ["APPWRITE_PROJECT_ID"].strip()
KEY = os.environ["APPWRITE_API_KEY"].strip()
if not KEY:
    print("API KEY IS EMPTY: the APPWRITE_API_KEY secret has no value (or only spaces). Re-create the secret and paste the key again.")
    sys.exit(1)
print("endpoint:", EP, "| project id length:", len(PID), "| api key length:", len(KEY))
H = {"X-Appwrite-Project": PID,
     "X-Appwrite-Key": KEY,
     "Content-Type": "application/json"}
DB_ENV = os.environ.get("APPWRITE_DATABASE_ID", "").strip()
DB, COL = (DB_ENV or "ehtemadat"), "approvals"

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
call("POST", f"/tablesdb/{DB}/tables", {
    "tableId": COL, "name": "Approvals", "rowSecurity": False,
    "permissions": ['read("any")']})
base = f"/tablesdb/{DB}/tables/{COL}/columns"
for key, size, arr in [("category",100,False),("company",300,False),("brand",300,False),
                       ("products",2000,False),("expiry",10,False),("notes",500,False),("phones",40,True)]:
    call("POST", base + "/string", {"key": key, "size": size, "required": False, "array": arr})
call("POST", base + "/boolean", {"key": "renewing", "required": False})

print("waiting for attributes...")
for _ in range(40):
    attrs = call("GET", base)["columns"]
    if attrs and all(a["status"] == "available" for a in attrs) and len(attrs) >= 8:
        break
    time.sleep(3)

data = json.load(open(os.path.join(os.path.dirname(__file__), "..", "assets", "data", "approvals.json"), encoding="utf-8"))
for d in data:
    doc = {k: d[k] for k in ("category","company","brand","products","expiry","notes","phones","renewing")}
    docp = f"/tablesdb/{DB}/tables/{COL}/rows"
    r = call("POST", docp, {"rowId": str(d["id"]), "data": doc})
    if r.get("conflict"):
        call("PATCH", f"{docp}/{d['id']}", {"data": doc})
print(f"done: {len(data)} approvals")
