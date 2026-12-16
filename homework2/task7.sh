#!/bin/bash

if [ "$#" -ne 1 ]; then
  echo "$0"
  exit 1
fi

target="$1"

if [ ! -e "$target" ]; then
  echo "Ошибка. Файл или директория не существуют"
  exit 1
fi

if [ -d "$target" ]; then
  echo "Список файлов в директории:"
  ls -p "$target" 
elif [ -f "$target" ]; then
  echo "Подробная информация о файле:"
  ls -l "$target"
  lines_count=$(wc -l < "$target")
  echo "Число строк: $lines_count"
fi
