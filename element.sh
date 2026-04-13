#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
	echo Please provide an element as an argument.
else
	INPUT=$1

	if [[ $INPUT =~ ^[0-9]+$ ]]
	then
  		START_QUERY=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE atomic_number = $INPUT")
	else
  	START_QUERY=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE symbol = '$INPUT' OR name = '$INPUT'")
	fi

  if [[ -z $START_QUERY ]]
	then
		echo I could not find that element in the database.
	else
		IFS='|' read ATOMIC_NUMBER SYMBOL NAME <<< "$START_QUERY"
		
		PROPERTIES_QUERY=$($PSQL "SELECT p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius, t.type FROM properties AS p INNER JOIN types AS t USING(type_id) WHERE p.atomic_number=$ATOMIC_NUMBER")
		IFS='|' read ATOMIC_MASS MP BP TYPE <<< "$PROPERTIES_QUERY"

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MP celsius and a boiling point of $BP celsius."
	fi
fi
