#!/bin/bash
#
# Генерирует отчет о файлах в указанной директории:
# выводит общее количество файлов, их суммарный размер и распределение по типам (расширениям).

if [ "$#" -ne 1 ]; then
  echo "Использование: $0 <путь_к_директории>"
  exit 1
fi

dir="$1"

if [ ! -d "$dir" ]; then
  echo "Ошибка: директория '$dir' не существует."
  exit 1
fi

echo "Отчет по директории: $dir"

# Считаем общее количество обычных файлов (включая вложенные папки)
total_files=$(find "$dir" -type f | wc -l)
echo "Всего файлов: $total_files"

# Считаем общий размер директории 
total_size=$(du -sh "$dir" | cut -f1)
echo "Общий размер: $total_size"

# 3. Группируем файлы по расширениям и считаем количество каждого типа
echo ""
echo "Количество файлов по типам:"

find "$dir" -type f | awk -F/ '
{
  filename = $NF
  if (filename ~ /\./ && filename !~ /^\.[^.]+$/) {
    n = split(filename, parts, ".")
    ext = tolower(parts[n])
  } else {
    ext = "без расширения"
  }
  count[ext]++
}
END {
  if (length(count) == 0) {
    print "  Файлов не найдено."
  } else {
    for (e in count) {
      printf "  .%s: %d\n", e, count[e]
    }
  }
}' | sort -k2 -nr
