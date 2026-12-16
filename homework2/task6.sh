#!/bin/bash

if [ "$#" -ne 2 ]; then
  echo "введите путь к файлу"
  exit 1

fi

filepath="$1"
organism="$2"

#
if [ ! -e "$filepath" ]; then
  echo "Ошибка. Файл не существует"

 exit 1

fi

#

if [ "$organism" != "human" ] \
&& [ "$organism" != "mouse" ] \
&& [ "$organism" != "rat" ] \
&& [ "$organism" != "fly" ]; then
  echo "Ошибка: организм не поддерживается."
  echo" Список поддерживаемых организмов: human, mouse, rat,fly"
  exit 1
else 
  echo "Обрабатываю $filepath"
  
fi
