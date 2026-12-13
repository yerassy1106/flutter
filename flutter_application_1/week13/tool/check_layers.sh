#!/usr/bin/env bash
bad_http=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)
bad_material=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)

if [ -n "$bad_http" ] || [ -n "$bad_material" ]; then
  [ -n "$bad_http" ] && echo "$bad_http"
  [ -n "$bad_material" ] && echo "$bad_material"
  exit 1
fi