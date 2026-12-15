greet() {
  local name=${1:-world}
  local punct=${2:-!}
  local greeting="${GREETING-Hello}"
  echo "$greeting, $name$punct"
}
greet
greet Ann
greet Bob ?
name_from_env="x"
greet "" .
