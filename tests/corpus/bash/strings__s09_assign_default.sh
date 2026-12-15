#!/bin/bash
unset u
echo "${u:=assigned}"
echo "u=$u"
e=""
echo "${e:=filled}"
echo "e=$e"
