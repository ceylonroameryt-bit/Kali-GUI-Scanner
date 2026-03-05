#!/bin/bash

# ===============================
# Kali GUI Scanner - All in One
# ===============================

TOOL_NAME="Kali GUI Scanner"
BASE_DIR="$HOME/kali_gui_scanner"
REPORT_DIR="$BASE_DIR/reports"

mkdir -p "$REPORT_DIR"

# --- GUI Input ---
TARGET=$(zenity --entry \
  --title="$TOOL_NAME" \
  --text="Enter Domain or IP:")

[ -z "$TARGET" ] && exit

SCAN_TYPE=$(zenity --list \
  --title="Scan Type" \
  --column="Select Scan Type" \
  "Quick Scan" \
  "Full Scan")

[ -z "$SCAN_TYPE" ] && exit

TARGET_DIR="$REPORT_DIR/$TARGET"
mkdir -p "$TARGET_DIR"

# --- Progress Bar ---
(
echo "10"; echo "# Running Nmap..."
nmap -sV -oN "$TARGET_DIR/nmap.txt" "$TARGET"

echo "40"; echo "# Running Nikto..."
nikto -h "$TARGET" -o "$TARGET_DIR/nikto.txt"

echo "70"; echo "# Running Metasploit auxiliary scan..."
msfconsole -q -x "
use auxiliary/scanner/http/http_version;
set RHOSTS $TARGET;
run;
exit" > "$TARGET_DIR/msf.txt"

echo "90"; echo "# Generating HTML Report..."
sleep 1
echo "100"; echo "# Scan Completed"
) | zenity --progress \
  --title="$TOOL_NAME" \
  --percentage=0 \
  --auto-close

# --- HTML Report Generator ---
HTML_REPORT="$TARGET_DIR/report.html"

cat <<EOF > "$HTML_REPORT"
<!DOCTYPE html>
<html>
<head>
<title>Pentest Report - $TARGET</title>
<style>
body { font-family: Arial; background: #0f172a; color: #e5e7eb; padding: 20px; }
h1, h2 { color: #38bdf8; }
pre {
  background: #020617;
  padding: 15px;
  border-radius: 8px;
  overflow-x: auto;
}
.section {
  margin-bottom: 30px;
}
.footer {
  margin-top: 40px;
  font-size: 12px;
  color: #94a3b8;
}
</style>
</head>
<body>

<h1>Penetration Test Report</h1>
<p><b>Target:</b> $TARGET</p>
<p><b>Date:</b> $(date)</p>

<div class="section">
<h2>Nmap Scan</h2>
<pre>$(cat "$TARGET_DIR/nmap.txt")</pre>
</div>

<div class="section">
<h2>Nikto Scan</h2>
<pre>$(cat "$TARGET_DIR/nikto.txt")</pre>
</div>

<div class="section">
<h2>Metasploit Auxiliary Scan</h2>
<pre>$(cat "$TARGET_DIR/msf.txt")</pre>
</div>

<div class="footer">
<p>⚠️ This report is generated for authorized testing only.</p>
</div>

</body>
</html>
EOF

zenity --info \
  --title="$TOOL_NAME" \
  --text="Scan completed!\n\nHTML report generated:\n$HTML_REPORT"

# Auto open report
xdg-open "$HTML_REPORT"
