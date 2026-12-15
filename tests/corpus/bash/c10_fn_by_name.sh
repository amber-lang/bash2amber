f() { echo hi; }
g() { "$@"; }
g f
h() { local fn=f; "$fn"; }
h
