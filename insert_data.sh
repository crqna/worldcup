#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

echo $($PSQL "TRUNCATE teams, games")

echo -e "\nCargando equipos..."
cat games.csv | cut -d',' -f3,4 | tr ',' '\n' | grep -vE 'winner|opponent' | sort -u | while read TEAM
do
  INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM') ON CONFLICT (name) DO NOTHING")
  if [[ $INSERT_TEAM_RESULT == "INSERT 0 1" ]]
  then
    echo "Insertado: $TEAM"
  fi
done


echo -e "\nCargando juegos..."
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != "year" ]]
  then
    
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) 
      VALUES($YEAR, '$ROUND', 
      (SELECT team_id FROM teams WHERE name='$WINNER'), 
      (SELECT team_id FROM teams WHERE name='$OPPONENT'), 
      $WINNER_GOALS, $OPPONENT_GOALS)")
    
    if [[ $INSERT_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "Juego insertado: $YEAR, $ROUND"
    fi
  fi
done