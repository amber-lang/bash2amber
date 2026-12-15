#!/bin/bash
! { true; }; echo "n1=$?"
! { false; }; echo "n2=$?"
{ false; true; } || echo "grp-or"
! ( exit 3 ); echo "n3=$?"
{ ! false; }; echo "n4=$?"
