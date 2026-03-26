# For Docker
## You need to run the following command for the very first time, to install the req. 
`docker compose build frontend-test`

## You run this command when everything is set up.
`docker compose run --rm frontend-test`

---

# For your local machine

## Set up the req.
- `sudo apt update`
- `sudo apt install chromium-browser -y`
- `export CHROME_BIN=/usr/bin/chromium-browser`
- `echo 'export CHROME_BIN=/usr/bin/chromium-browser' >> ~/.bashrc`
- `source ~/.bashrc`

## Run
- `npm run test`
