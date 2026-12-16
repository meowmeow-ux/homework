#!/bin/bash

if [ "$#" -ne 1 ]; then
  echo "Использование: $0 <путь_к_файлу>"
  exit 1
fi

filepath="$1"

# Проверяем существование файла
if [ ! -f "$filepath" ]; then
  echo "Ошибка: файл '$filepath' не существует или это директория."
  exit 1
fi

# Проверяем, что файл не пустой
if [ ! -s "$filepath" ]; then
  echo "Ошибка: файл пуст."
  exit 1
fi

# Определяем формат по расширению (приводим к нижнему регистру на случай .CSV или .TSV)
extension="${filepath##*.}"
extension_lower=$(echo "$extension" | tr '[:upper:]' '[:lower:]')

# Delimiter - rasdelitel'
if [ "$extension_lower" = "csv" ]; then
  delimiter=","
  echo "Формат файла: CSV (разделитель — запятая)"
elif [ "$extension_lower" = "tsv" ]; then
  delimiter=$'\t'
  echo "Формат файла: TSV (разделитель — табуляция)"
else
  echo "Ошибка: неподдерживаемый формат '.$extension'. Ожидается .csv или .tsv"
  exit 1
fi

# Проверяем одинаковое количество столбцов во всех строках с помощью awk
awk -F"$delimiter" '
NR == 1 {
  expected_cols = NF
}
NF != expected_cols {
  printf "Ошибка в строке %d: найдено %d столбцов (ожидалось %d)\n", NR, NF, expected_cols
  has_error = 1
}
END {
  if (has_error) {
    exit 1
  } else {
    printf "Файл корректен: во всех %d строках по %d столбцов.\n", NR, expected_cols
  }
}' "$filepath"
