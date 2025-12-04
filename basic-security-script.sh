#!/bin/bash

set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${RED}Always run this script logged in as the ROOT user.${NC}"

if [[ "$EUID" -ne 0 ]]; then
    echo -e "${YELLOW} This script must be run as root. Exiting.${NC}"
    exit 1
fi

read -p "Do you have a main user created? (yes/no): " answer5
case "${answer5}" in
	yes|y|Yes|YEs|YES|yES|yeS|yEs)
		echo "Continuing..."
		;;
	no|n|No|NO|nO)
		echo -e "${BLUE}=========================================================${NC}"
		echo
		echo "Creating user so that you can add the ssh key to their home directory..."
		
		read -p "Username: " USERNAME
		echo "Creating user ${USERNAME} with sudo access..."
		adduser $USERNAME
		usermod -aG sudo $USERNAME
		echo "User created with home directory."
		echo
		echo "Exiting gracefully..."
		exit 0
		;;
	*)
		echo "Invalid option. Exiting..."
		exit 0
		;;
esac

echo -e "Before doing anything else, add ${YELLOW}YOUR LOCAL SSH KEY${NC} to this VPS using ssh-copy-id or using the manual copy method."
echo -e "${BLUE}=========================================================${NC}"
echo
echo -e "Failure to add the correct key will abso-fucking-lutely lock you out of this server, so make sure you fucking do that."
echo -e "${BLUE}=========================================================${NC}"
echo
echo -e "In case you didn't add them either exit or type yes in the following prompt and the script will exit ${YELLOW}WITHOUT${NC} modifying anything."
echo -e "${BLUE}=========================================================${NC}"
echo
read -p "Exit to add the keys? (yes/no): " answer

case "${answer}" in
	yes|y|Yes|YEs|YES|yES|yeS|yEs)
		echo -e "${YELLOW}Make sure you use your newly created user to copy the ssh key to.${NC}"
		echo "Exiting gracefully..."
		exit 0
		;;
	no|n|No|NO|nO)
		read -p "Are you absolutely sure? (yes/no): " answer4

		case "${answer4}" in
			yes|y|Yes|YEs|YES|yES|yeS|yEs)
				echo "Okay, continuing at your own risk."
				;;
			no|n|No|NO|nO)
				echo -e "${YELLOW}Make sure you use your newly created user to copy the ssh key to.${NC}"
				echo "Exiting gracefully..."
				exit 0
				;;
			*)
				echo "Invalid option. Exiting..."
				exit 0
				;;
		esac
		;;
	*)
		echo "Invalid option. Exiting..."
		exit 0
		;;
esac
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Updating packages list..."
apt update
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Upgrading packages..."
apt upgrade -y
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Done upgrading."

# echo "Whats the VPS IP?"
# read -p "Enter IP here: " IPADDRESS
# echo
# echo -e "What's the file name of your ${YELLOW}LOCAL${NC} ssh id?"
# read -p "Filename (NO PUB/EXTENSION!): " FILENAME

# echo -e "Modifying ${YELLOW}~/.ssh/config${NC}..."

# if [ ! -f /home/$USERNAME/.ssh/config ]; then
# 	echo "SSH config file not found. Creating it..."
# cat << EOF > /home/$USERNAME/.ssh/config 
# # Personal Project Server
# 	Host project-vps
# 	HostName $IPADDRESS
# 	User $USERNAME
# 	IdentityFile ~/.ssh/$FILENAME
# EOF
# else 
# 	echo "SSH config file exists, do you want to append text at the end of it, or cancel?"
# 	echo "Note that appending could be destructive, in most cases it isn't but there's always a risk."
# 	echo "1) Append text at the end"
# 	echo "2) Cancel and exit"
# 	read -p "Enter your choice (1-2): " choice

# 	case $choice in 
# 		1)
# 		echo -e "Picked option 1). Appending text at the end of the ${YELLOW}~/.ssh/config${NC} file..."
# cat << EOF >> ~/.ssh/config
# # Personal Project Server
# Host project-vps
# 	HostName $IPADDRESS
# 	User $USERNAME
# 	IdentityFile ~/.ssh/$FILENAME
# EOF
# 		echo "Done appending. Printing your config file..."
# 		cat ~/.ssh/config
# 		;;

# 		2)
# 		echo "Picked option 2), exiting without modifying any files."
# 		exit 0
# 		;;

# 		*)
# 		echo "Invalid option. Exiting.."
# 		exit 0
# 		;;
# 	esac
# fi


echo -e "${BLUE}=========================================================${NC}"
echo
echo "Continuing..."
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo -e "Modifying ${YELLOW}sshd_config${NC}"
sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config
OUTPUT=$(grep -E '^#?PasswordAuthentication' /etc/ssh/sshd_config)
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Added: ${OUTPUT}"
echo
echo -e "${BLUE}=========================================================${NC}"
echo
sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config
OUTPUT2=$(grep -E '^#?PermitRootLogin' /etc/ssh/sshd_config)
echo "Added: ${OUTPUT2}"
echo
echo -e "${BLUE}=========================================================${NC}"
echo

echo "Restarting SSH process..."
systemctl restart sshd.service
echo "Done."
echo

echo -e "${BLUE}=========================================================${NC}"
echo
echo "Do you want to add another user?"
read -p "Choose (yes/no): " answer2

case "${answer2}" in
	yes|y|Yes|YEs|YES|yES|yeS|yEs)
		read -p "New user name: " USERNAME2
		echo "Adding user ${USERNAME2}..."
		
		adduser $USERNAME2
		echo
		echo -e "${BLUE}=========================================================${NC}"
		echo
		echo "Adding sudo access to user ${USERNAME2}..."
		usermod -aG sudo $USERNAME2

		echo "Done adding."
		echo
		echo -e "${BLUE}=========================================================${NC}"
		echo

		read -p "Do you want another one? (yes/no): " answer3

		case "${answer3}" in 
			yes|y|Yes|YEs|YES|yES|yeS|yEs)
				read -p "2nd new user name: " USERNAME3
				echo "Adding user ${USERNAME3}..."

				adduser $USERNAME3
				echo
				echo -e "${BLUE}=========================================================${NC}"
				echo
				echo "Adding sudo access to user ${USERNAME3}..."
				usermod -aG sudo $USERNAME3
				echo "Done adding."
				;;
			no|n|No|NO|nO)
				echo "Okay then!"
				;;
			*)
				echo "Invalid option."
				;;
		esac
		echo "Continuing script..."
		;;
	no|n|No|NO|nO)
		echo "Continuing without creating any new users..."
		;;
	*)
		echo "Invalid option."
		;;
esac
echo
echo -e "${BLUE}=========================================================${NC}"
echo
echo "Script completed. Thank you!"
exit 1