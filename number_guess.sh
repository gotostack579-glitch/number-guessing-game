#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

USER_ROW=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME';")

if [[ -z $USER_ROW ]]
then
  $PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0);" > /dev/null
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  GAMES_PLAYED=0
  BEST_GAME=""
else
  IFS="|" read -r USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read GUESS
  TRIES=$((TRIES + 1))

  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  if (( GUESS == SECRET_NUMBER ))
  then
    break
  elif (( GUESS > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done

NEW_GAMES_PLAYED=$((GAMES_PLAYED + 1))

if [[ -z $BEST_GAME ]] || (( TRIES < BEST_GAME ))
then
  NEW_BEST_GAME=$TRIES
else
  NEW_BEST_GAME=$BEST_GAME
fi

$PSQL "UPDATE users SET games_played = $NEW_GAMES_PLAYED, best_game = $NEW_BEST_GAME WHERE username = '$USERNAME';" > /dev/null

echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
