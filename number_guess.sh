#!/bin/bash 
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
# $($PSQL "select ")

START_PROGRAM()
{
  echo -e "Enter your username:"
  read username

  username_length=${#username}  

  random_value=$(( (RANDOM%1000) + 1 ))  
  echo -e "Random value: $random_value."

  if [[ $username_length -gt 22 ]]
  then 
    echo -e "\nCan't use username $username, has more than 22 characters."
    START_PROGRAM
  else 
    HANDLE_USER  
  fi

}

HANDLE_USER()
{
  user=$($PSQL "select name from users where name = '$username' ")

  if [[ ! -z $user ]]
  then 
    user_id=$($PSQL "select user_id from users where name = '$username' ")
    games_played=$($PSQL "select count(*) from users inner join games using(user_id) where user_id = $user_id ")
    best_game=$($PSQL "select min(guesses) from users inner join games using(user_id) where user_id = $user_id group by user_id ")
    echo -e "\nWelcome back, $username! You have played $games_played games, and your best game took $best_game guesses."    
    PLAY_GAME
  else 
    echo -e "\nWelcome, $username! It looks like this is your first time here."
    SAVE_USER
  fi

}



PLAY_GAME()
{
  echo -e "\nGuess the secret number between 1 and 1000:"
 

  i=0
  lower_guesses=0
  higher_guesses=0

  while true
  do 
    ((i++))

    read guess

    if [[ ! $guess =~ ^[0-9]+$  ]]
    then 
      echo -e "\nThat is not an integer, guess again:"

    elif [[ $guess -gt $random_value ]]
    then
      ((lower_guesses++))
      echo -e "\nIt's lower than that, guess again:"      
      

    elif [[ $guess -lt $random_value ]]
    then 
      ((higher_guesses++))
      echo -e "\nIt's higher than that, guess again:"
      

    elif [[ $guess -eq $random_value ]]
    then
      echo -e "\nYou guessed it in $i tries. The secret number was $random_value. Nice job!"
      record_game=$($PSQL "insert into games (user_id, guesses) values ($user_id, $i)")
      break
    fi

  done

}


SAVE_USER()
{
  save_user=$($PSQL "insert into users (name) values ('$username') ");
  user_id=$($PSQL "select user_id from users where name = '$username' ")
  PLAY_GAME
}



START_PROGRAM
