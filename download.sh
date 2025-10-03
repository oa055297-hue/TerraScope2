#!/bin/bash

GREP_OPTIONS=\'\'

cookiejar=$(mktemp cookies.XXXXXXXXXX)
netrc=$(mktemp netrc.XXXXXXXXXX)
chmod 0600 "$cookiejar" "$netrc"
function finish {
  rm -rf "$cookiejar" "$netrc"
}

trap finish EXIT
WGETRC="$wgetrc"

prompt_credentials() {
    echo "Enter your Earthdata Login or other provider supplied credentials"
    read -p "Username (astar2008): " username
    username=${username:-astar2008}
    read -s -p "Password: " password
    echo "machine urs.earthdata.nasa.gov login $username password $password" >> $netrc
    echo
}

exit_with_error() {
    echo
    echo "Unable to Retrieve Data"
    echo
    echo $1
    echo
    echo "https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025273.061.2025274194542/MCD19A2CMG.A2025273.061.2025274194542.hdf"
    echo
    exit 1
}

prompt_credentials
  detect_app_approval() {
    approved=\`curl -s -b "$cookiejar" -c "$cookiejar" -L --max-redirs 5 --netrc-file "$netrc" https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025273.061.2025274194542/MCD19A2CMG.A2025273.061.2025274194542.hdf -w '\\n%{http_code}' | tail  -1\`
    if [ "$approved" -ne "200" ] && [ "$approved" -ne "301" ] && [ "$approved" -ne "302" ]; then
        # User didn't approve the app. Direct users to approve the app in URS
        exit_with_error "Please ensure that you have authorized the remote application by visiting the link below "
    fi
}

setup_auth_curl() {
    # Firstly, check if it require URS authentication
    status=$(curl -s -z "$(date)" -w '\\n%{http_code}' https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025273.061.2025274194542/MCD19A2CMG.A2025273.061.2025274194542.hdf | tail -1)
    if [[ "$status" -ne "200" && "$status" -ne "304" ]]; then
        # URS authentication is required. Now further check if the application/remote service is approved.
        detect_app_approval
    fi
}

setup_auth_wget() {
    # The safest way to auth via curl is netrc. Note: there's no checking or feedback
    # if login is unsuccessful
    touch ~/.netrc
    chmod 0600 ~/.netrc
    credentials=$(grep 'machine urs.earthdata.nasa.gov' ~/.netrc)
    if [ -z "$credentials" ]; then
        cat "$netrc" >> ~/.netrc
    fi
}

fetch_urls() {
  if command -v curl >/dev/null 2>&1; then
      setup_auth_curl
      while read -r line; do
        # Get everything after the last '/'
        filename="${line##*/}"

        # Strip everything after '?'
        stripped_query_params="${filename%%\\?*}"

        curl -f -b "$cookiejar" -c "$cookiejar" -L --netrc-file "$netrc" -g -o $stripped_query_params -- $line && echo || exit_with_error "Command failed with error. Please retrieve the data manually."
      done;
  elif command -v wget >/dev/null 2>&1; then
      # We can't use wget to poke provider server to get info whether or not URS was integrated without download at least one of the files.
      echo
      echo "WARNING: Can't find curl, use wget instead."
      echo "WARNING: Script may not correctly identify Earthdata Login integrations."
      echo
      setup_auth_wget
      while read -r line; do
        # Get everything after the last '/'
        filename="${line##*/}"

        # Strip everything after '?'
        stripped_query_params="${filename%%\\?*}"

        wget --load-cookies "$cookiejar" --save-cookies "$cookiejar" --output-document $stripped_query_params --keep-session-cookies -- $line && echo || exit_with_error "Command failed with error. Please retrieve the data manually."
      done;
  else
      exit_with_error "Error: Could not find a command-line downloader.  Please install curl or wget"
  fi
}

fetch_urls <<'EDSCEOF'
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025273.061.2025274194542/MCD19A2CMG.A2025273.061.2025274194542.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025272.061.2025273183648/MCD19A2CMG.A2025272.061.2025273183648.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025271.061.2025272174653/MCD19A2CMG.A2025271.061.2025272174653.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025270.061.2025271173256/MCD19A2CMG.A2025270.061.2025271173256.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025269.061.2025270175616/MCD19A2CMG.A2025269.061.2025270175616.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025268.061.2025269202119/MCD19A2CMG.A2025268.061.2025269202119.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025267.061.2025268182012/MCD19A2CMG.A2025267.061.2025268182012.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025266.061.2025268142423/MCD19A2CMG.A2025266.061.2025268142423.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025265.061.2025266233240/MCD19A2CMG.A2025265.061.2025266233240.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025264.061.2025265201546/MCD19A2CMG.A2025264.061.2025265201546.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025263.061.2025264172447/MCD19A2CMG.A2025263.061.2025264172447.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025262.061.2025263221159/MCD19A2CMG.A2025262.061.2025263221159.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025261.061.2025262171540/MCD19A2CMG.A2025261.061.2025262171540.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025260.061.2025261195803/MCD19A2CMG.A2025260.061.2025261195803.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025259.061.2025260173843/MCD19A2CMG.A2025259.061.2025260173843.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025258.061.2025259173334/MCD19A2CMG.A2025258.061.2025259173334.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025257.061.2025258231009/MCD19A2CMG.A2025257.061.2025258231009.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025256.061.2025258224718/MCD19A2CMG.A2025256.061.2025258224718.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025255.061.2025256182558/MCD19A2CMG.A2025255.061.2025256182558.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025254.061.2025255231937/MCD19A2CMG.A2025254.061.2025255231937.hdf
https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/MCD19A2CMG.061/MCD19A2CMG.A2025253.061.2025255225041/MCD19A2CMG.A2025253.061.2025255225041.hdf
EDSCEOF

