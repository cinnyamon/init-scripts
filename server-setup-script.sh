#!/bin/bash

set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${RED}Always run this script logged in as your main user without elevated (sudo) privileges. It will prompt you for it automatically.${NC}"

if ! sudo -v &>/dev/null; then
    echo "You will need sudo privileges to run this script."
    exit 1
fi

echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Updating packages list..."
sudo apt update
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Upgrading packages..."
sudo apt upgrade -y
echo "Done upgrading."
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Installing PostgreSQL..."
if sudo apt-get install -y postgresql postgresql-contrib; then
  echo "PostgreSQL installed successfully."
else
  echo "PostgreSQL failed to install."
fi
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Starting PostgreSQL..."
sudo systemctl start postgresql.service
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Checking status..."
if sudo systemctl is-active --quiet postgresql; then
  echo "PostgreSQL is running. Continuing..."
else 
  echo "Failed to start PostgreSQL."
fi
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Initializing Database..."
OUTPUT5=$(sudo ls /var/lib/postgresql/14/main/)
echo "Database cluster: ${OUTPUT5}"
echo -e "${YELLOW}InitDB ran automatically due to installing PostgreSQL using Aptitude.${NC}"
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Restarting PostgreSQL service..."
sudo systemctl restart postgresql.service
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Script will begin running the SQL database schema creation."
echo "You WILL be asked to input several variables needed e.g.: username, password, table names etc."
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "If you decide to input custom names for the tables, you MUST change the postgres-setup.sql file to reflect these changes."
echo -e "${YELLOW}Specifically you must change the REFERENCES... and TRIGGER...${NC}"
echo
echo -e "${RED}Failure to do so will result in script failure.${NC} You have been warned."
echo
echo "Username, password and Database Name can be changed without affecting anything."
echo
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Please input your new PostgreSQL username:"
read -p "Username: (Must be the same as linux user): " USERNAME

echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo
echo "Please input your new DB password:"
read -s PASSWORD

echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo
echo -e "Please input your Database name ${YELLOW}(different from username)${NC}:"
read -p "Database name: " DBNAME
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Trying to create new postgresql user..."
OUTPUT3=$(sudo -u postgres psql -c "CREATE USER $USERNAME WITH PASSWORD '$PASSWORD' CREATEDB;")
echo "Create user query: ${OUTPUT3}"
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Trying to create new postgresql Database..."
OUTPUT4=$(sudo -u postgres psql -c "CREATE DATABASE $DBNAME WITH OWNER = $USERNAME ENCODING = 'UTF8' LC_COLLATE = 'C' LC_CTYPE = 'C' TEMPLATE = template0 ALLOW_CONNECTIONS = true;")
echo "Create DB query: ${OUTPUT4}"
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Now you must choose whether you want the default options for table names or not."
echo "1) Default Table Names"
echo "2) Custom Table Names"
read -p "Enter your choice (1-2): " choice

case $choice in 
  1)
    echo "Picked option 1). Using default table names..."
    
    TABLE1="accounts"
    TABLE2="media"
    TABLE3="media_versions"
    TABLE4="metadata"
    TABLE5="site_settings"
    TABLE6="local_media"
    TABLE7="chat_messages"
    TABLE8="local_media_likes"
    ;;

  2)
    echo -e "${RED}Remember${NC}. You ${RED}MUST${NC} edit and save the postgres-setup.sql file or exit this script, edit the file then run this script again. Otherwise this script will ${RED}fail${NC}."

    read -p "Table 1: " TABLE1
    read -p "Table 2: " TABLE2
    read -p "Table 3: " TABLE3
    read -p "Table 4: " TABLE4
    read -p "Table 5: " TABLE5
    read -p "Table 6: " TABLE6
    read -p "Table 7: " TABLE7
    read -p "Table 8: " TABLE8
    ;;
  
  *)
    echo -e "${RED}Invalid selection${NC}. Using default table names..."

    TABLE1="accounts"
    TABLE2="media"
    TABLE3="media_versions"
    TABLE4="metadata"
    TABLE5="site_settings"
    TABLE6="local_media"
    TABLE7="chat_messages"
    TABLE8="local_media_likes"
    ;;

esac
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Your selected table name variables:"
echo "Table 1: ${TABLE1}"
echo "Table 2: ${TABLE2}"
echo "Table 3: ${TABLE3}"
echo "Table 4: ${TABLE4}"
echo "Table 5: ${TABLE5}"
echo "Table 6: ${TABLE6}"
echo "Table 7: ${TABLE7}"
echo "Table 8: ${TABLE8}"
echo

# echo "Exporting variables to be used in PSQL environment..."
# export USERNAME PASSWORD DBNAME TABLE1 TABLE2 TABLE3 TABLE4 TABLE5 TABLE6 TABLE7 TABLE8
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo -e "Running ${YELLOW}postgres-setup.sql${NC} using provided variables..."
psql \
  -U "$USERNAME" \
  -d "$DBNAME" \
  -v USERNAME="$USERNAME" \
  -v PASSWORD="$PASSWORD" \
  -v DBNAME="$DBNAME" \
  -v TABLE1="$TABLE1" \
  -v TABLE2="$TABLE2" \
  -v TABLE3="$TABLE3" \
  -v TABLE4="$TABLE4" \
  -v TABLE5="$TABLE5" \
  -v TABLE6="$TABLE6" \
  -v TABLE7="$TABLE7" \
  -v TABLE8="$TABLE8" \
  -f postgres-setup.sql
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Displaying tables..."
OUTPUT=$(psql -U $USERNAME -d $DBNAME -c "\dt")
echo "$OUTPUT"
echo
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Displaying SELECT example from table $TABLE4"
SELECT=$(psql -U $USERNAME -d $DBNAME -c "SELECT * FROM $TABLE4")
echo "$SELECT"
echo
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo -e "Now installing the following packages: ${BLUE}npm, redis, redis-server, nginx.${NC}"
echo "Installing packages..."
if sudo apt-get install -y npm redis redis-server, nginx; then
  echo "Packages installed successfully."
else
  echo "Some or all packages failed to install."
fi
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Stopping redis-server.service to modify its config file..."
sudo systemctl stop redis-server.service
sudo systemctl stop redis.service
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Copying redis.conf to your user's home folder..."
PROMPT="$USERNAME"
[[ -n "$USERNAME2" ]] && PROMPT="$PROMPT/$USERNAME2"
[[ -n "$USERNAME3" ]] && PROMPT="$PROMPT/$USERNAME3"

read -p "Which user to copy files to? ($PROMPT): " TARGET_USER

case "${TARGET_USER}" in
  "$USERNAME")
    echo "Copying config file to ${USERNAME}'s home folder..."
    mkdir /home/$USERNAME/.redis
    sudo cp /etc/redis/redis.conf /home/$USERNAME/.redis/redis.conf
    echo "Done. Continuing..."
    ;;
  "$USERNAME2")
    echo "Copying config file to ${USERNAME2}'s home folder..."
    mkdir /home/$USERNAME2/.redis
    sudo cp /etc/redis/redis.conf /home/$USERNAME2/.redis/redis.conf
    echo "Done. Continuing..."
    ;;
  "$USERNAME3")
    echo "Copying config file to ${USERNAME3}'s home folder..."
    mkdir /home/$USERNAME3/.redis
    sudo cp /etc/redis/redis.conf /home/$USERNAME3/.redis/redis.conf
    echo "Done. Continuing..."
    ;;
  *) 
    echo "Invalid user. Error."
    exit 0
    ;;
esac
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Which port should redis run on? Default (6379)"
while true; do
    read -p "Port: (any/6379) " PORTADDRESS
    if [[ "$PORTADDRESS" =~ ^[0-9]+$ ]]; then
        break
    else
        echo "Invalid input. Please enter numbers only."
    fi
done


case "${PORTADDRESS}" in 
  *)
    echo "Picked ${PORTADDRESS}. Changing redis.conf to reflect your changes..."
    sudo sed -i "s/^#\?port .*/port ${PORTADDRESS}/" /etc/redis/redis.conf
    ;;
  6379)
    echo "Using default port..."
    ;;
esac
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Enabling autostart for redis on boot..."
sudo systemctl enable redis-server
echo "Restarting redis service..."
sudo systemctl restart redis-server
sudo systemctl restart redis
echo "Done."
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Installing pm2 package as daemon to always run the server..."
echo
echo -e "${BLUE}=========================================================${NC}"
echo
npm install pm2
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Done installing pm2 package."

echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Now configuring Nginx..."
echo "Enabling nginx service..."
sudo systemctl enable nginx
sudo systemctl start nginx
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo -e "Creating site name folder under ${YELLOW}/var/www/.../${NC}"
read -p "What's your site's name? (No spaces): " SITE_NAME
sudo mkdir -p /var/www/$SITE_NAME
echo
echo -e "${BLUE}=========================================================${NC}"
echo

PROMPT2="$USERNAME"
[[ -n "$USERNAME2" ]] && PROMPT="$PROMPT/$USERNAME2"
[[ -n "$USERNAME3" ]] && PROMPT="$PROMPT/$USERNAME3"

if [[ -z "$PROMPT2" ]] then
  PROMPT2=$USER
fi

echo "Changing folder permissions to main user..."
read -p "Which user to give owner perms to? ($PROMPT2): " TARGET_USER2

case "${TARGET_USER2}" in
  "$USERNAME")
    echo "Giving owner permissions to ${USERNAME}..."
    
    sudo chown -R $USERNAME:$USERNAME /var/www/$SITE_NAME
    echo "Done. Continuing..."
    ;;
  "$USERNAME2")
    echo "Giving owner permissions to ${USERNAME2}..."
    
    sudo chown -R $USERNAME2:$USERNAME2 /var/www/$SITE_NAME
    echo "Done. Continuing..."
    ;;
  "$USERNAME3")
    echo "Giving owner permissions to ${USERNAME3}..."
    
    sudo chown -R $USERNAME3:$USERNAME3 /var/www/$SITE_NAME
    echo "Done. Continuing..."
    ;;
  *) 
    echo "Invalid user. Error."
    exit 0
    ;;
esac

echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Creating $SITE_NAME nginx config..."
sudo touch /etc/nginx/sites-available/$SITE_NAME

echo "Populating with server config..."
echo -e "${BLUE}=========================================================${NC}"
echo

echo "If you know the port on which your nodejs server will run, input it, otherwise leave empty."
read -p "NodeJS server port: " SERVER_PORT

if [[ -n "$SERVER_PORT" ]]; then
  echo -e "Chose port ${BLUE}$SERVER_PORT${NC}, populating config file with it..."
sudo bash -c "cat << 'EOF' > /etc/nginx/sites-available/$SITE_NAME
server {
  listen 80;
  listen [::]:80;

  server_name _;

  location / {
    proxy_pass http://localhost:$SERVER_PORT;

    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection \"upgrade\";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
  }
}
EOF"
  echo "Done. Continuing..."
else
  echo -e "${YELLOW}Since you didn't input any port, make sure that once you know about it, use the following command to edit the port:${NC}"
  echo -e "${BLUE}sudo nano /etc/nginx/sites-available/$SITE_NAME${NC}"
  echo "Populating with default port..."
sudo bash -c "cat << 'EOF' > /etc/nginx/sites-available/$SITE_NAME
server {
  listen 80;
  listen [::]:80;

  server_name _;

  location / {
    proxy_pass http://localhost:8000;

    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection \"upgrade\";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
  }
}
EOF"
fi
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo -e "Linking config to ${BLUE}/etc/nginx/sites-enabled${NC}"
sudo ln -s /etc/nginx/sites-available/$SITE_NAME /etc/nginx/sites-enabled/

echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Testing new nginx config for errors..."
sudo nginx -t && sudo service nginx reload
sudo systemctl start nginx

echo "Done, testing successfully completed."
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo
echo "Start your site by copying, modifying and running the following command:"
echo
echo "pm2 start /dir/server.js --name site-name"
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Script has reached the end. Thank you!"
exit 1