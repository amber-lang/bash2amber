f() { echo hi; }
g() { local fn=f; "$fn"; }
g
