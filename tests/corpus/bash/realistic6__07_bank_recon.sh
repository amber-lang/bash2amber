#!/bin/bash
# Reconcile a ledger against a bank statement, both written to temp files
dir=$(mktemp -d)
cat > "$dir/ledger.csv" <<'L'
2024-01-02,rent,-1200.00
2024-01-03,salary,3000.00
2024-01-05,coffee,-4.50
2024-01-09,utilities,-88.10
2024-01-11,refund,20.00
L
cat > "$dir/bank.csv" <<'B'
2024-01-02,rent,-1200.00
2024-01-03,salary,3000.00
2024-01-05,coffee,-4.75
2024-01-09,utilities,-88.10
2024-01-12,transfer,-500.00
B

matched=0
unmatched=0
mismatch=0
balance=0
while IFS=, read -r date desc amt; do
  if grep -q "^$date,$desc,$amt\$" "$dir/bank.csv"; then
    matched=$((matched + 1))
  elif grep -q "^$date,$desc," "$dir/bank.csv"; then
    bank_amt=$(grep "^$date,$desc," "$dir/bank.csv" | cut -d, -f3)
    printf 'MISMATCH %s %s ledger=%s bank=%s\n' "$date" "$desc" "$amt" "$bank_amt"
    mismatch=$((mismatch + 1))
  else
    echo "UNMATCHED ledger: $date $desc $amt"
    unmatched=$((unmatched + 1))
  fi
  balance=$(echo "$balance + $amt" | bc 2>/dev/null || echo "$balance")
done < "$dir/ledger.csv"

while IFS=, read -r date desc amt; do
  if ! grep -q "^$date,$desc," "$dir/ledger.csv"; then
    echo "UNMATCHED bank: $date $desc $amt"
    unmatched=$((unmatched + 1))
  fi
done < "$dir/bank.csv"

echo "matched=$matched mismatch=$mismatch unmatched=$unmatched"
rm -rf "$dir"
if (( mismatch + unmatched > 0 )); then
  exit 1
fi
