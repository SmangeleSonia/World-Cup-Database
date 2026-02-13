#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# remove any existing rows to start fresh
$PSQL "TRUNCATE TABLE games, teams"

# read through games.csv and insert teams and games
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WGOALS OGOALS; do
  # skip the header row
  if [[ $YEAR != "year" ]]
  then
    # insert winner team if not present and get id
    WIN_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    if [[ -z $WIN_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$WINNER')"
      WIN_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    fi
    # insert opponent team if not present and get id
    OPP_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    if [[ -z $OPP_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')"
      OPP_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    fi
    # insert the game record
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WIN_ID, $OPP_ID, $WGOALS, $OGOALS)"
  fi
done
