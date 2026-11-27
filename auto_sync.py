import json
import urllib.request
from datetime import datetime, timezone, timedelta

DDN_URL = "http://soft.ddnbd.com/api/client/7A06D911-E16A-F596-74CB-38C97E1737CB/client-info?client_id=DAG27393&client_password=01571305606&action=live"
SUPA_URL = "https://qwshtbuvvsxehrkomukd.supabase.co"
SUPA_KEY = "sb_publishable_iFwTS5TmnBxIMqJzIcRXcA_MhTMeKJs"
BUCKET = "DDN"
USER_EMAIL = "mamavhuk1@gmail.com"

def parse_size_mb(size_str):
    if not size_str:
        return 0.0
    parts = size_str.strip().split()
    val = float(parts[0])
    unit = parts[1].upper() if len(parts) > 1 else "MB"
    if unit == "TB": return val * 1024 * 1024
    if unit == "GB": return val * 1024
    if unit == "KB": return val / 1024
    if unit == "B": return val / (1024 * 1024)
    return val

def main():
    req = urllib.request.Request(DDN_URL, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=20) as res:
        data = json.loads(res.read().decode())

    online = data.get("live_status", {}).get("original", {}).get("online")
    if not online or not isinstance(online, dict):
        print("User currently offline on DDN.")
        return

    bd_tz = timezone(timedelta(hours=6))
    now = datetime.now(bd_tz)

    session_id = str(online.get("session-id"))
    down_mb = round(parse_size_mb(online.get("interface_tx_byte")), 2)
    up_mb = round(parse_size_mb(online.get("interface_rx_byte")), 2)

    new_record = {
        "user_email": USER_EMAIL,
        "session_id": session_id,
        "month": now.strftime("%Y-%m"),
        "date": now.strftime("%Y-%m-%d"),
        "uptime": online.get("uptime", "0s"),
        "download_mb": down_mb,
        "upload_mb": up_mb,
        "total_mb": round(down_mb + up_mb, 2),
        "updated_at": now.strftime("%Y-%m-%d %H:%M:%S")
    }

    file_path = f"{USER_EMAIL}/sessions_backup.json"
    storage_url = f"{SUPA_URL}/storage/v1/object/{BUCKET}/{file_path}"

    existing = []
    try:
        get_req = urllib.request.Request(storage_url, headers={
            "apikey": SUPA_KEY,
            "Authorization": f"Bearer {SUPA_KEY}"
        })
        with urllib.request.urlopen(get_req, timeout=15) as r:
            existing = json.loads(r.read().decode())
    except Exception:
        existing = []

    updated = False
    for i, item in enumerate(existing):
        if str(item.get("session_id")) == session_id:
            existing[i] = new_record
            updated = True
            break
    if not updated:
        existing.insert(0, new_record)

    post_req = urllib.request.Request(
        storage_url,
        data=json.dumps(existing, indent=2).encode("utf-8"),
        method="POST",
        headers={
            "apikey": SUPA_KEY,
            "Authorization": f"Bearer {SUPA_KEY}",
            "Content-Type": "application/json",
            "x-upsert": "true"
        }
    )
    with urllib.request.urlopen(post_req, timeout=20) as post_res:
        print("Backup status:", post_res.status, "Session:", session_id)

if __name__ == "__main__":
    main()
