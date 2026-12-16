#!/bin/bash

if [ "$#" -ne 1 ]; then
  echo "нужно ввести путь к файлу"
  exit 1
fi

filepath="$1"

if [ -e "$filepath" ]; then
  filename=$(basename "$filepath")
  
#пробуем создать ссылку и проверяем, удалось ли 

  if ln -s "$filepath" "./$filename"; then
     echo "Создана мягкая ссылка на файл в рабочей директории"
  else
     echo "Не удалось создать ссылку (возможно, она уже существует)"
  fi
else
   echo "Ошибка: файл не существует"
   exit 1
fi
