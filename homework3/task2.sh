#!/bin/bash

# Создает резервные копии всех .txt файлов в указанной директории,
# добавляет к их именам текущую дату.

if [ "$#" -ne 1 ]; then
  echo "Использование: $0 <путь_к_директории>"
  exit 1
fi

dir="$1"

if [ ! -d "$dir" ]; then
  echo "Ошибка: директории не существует"
  exit 1
fi

today=$(date +%Y-%m-%d)

for file in "$dir"/*.txt; do
  if [ -f "$file" ]; then
    filename=$(basename "$file" .txt)
    cp "$file" "$dir/${filename}_${today}.txt"
    echo "Скопирован: ${filename}_${today}.txt"
  fi
done
