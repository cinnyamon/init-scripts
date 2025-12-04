# Scripts for initializing a brand new VPS.

Uses bash scripts to set up some basic security like an SSH key and disabling password login as well as root login on the server.

Also sets up your PostgreSQL database with your desired username and password and custom db name.

If you need custom sql database tables then either modify the file and pass in the needed variables yourself with -v or leave the setup file empty.

It also sets up nginx, redis and pm2.

Installs the following packages:

```
- nginx
- pm2
- postgresql
- redis
- upgrades anything else you have on ur system
```

## These scripts assume you're using Ubuntu (preferably 22.04) with Aptitude and SystemD(iddy).
