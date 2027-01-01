# TTB Spark Automation Test

## Setup
    pip install -r requirements.txt

For mobile tests: install Appium 2 (`appium driver install uiautomator2`), start an Android emulator, run `appium`,
and copy `app/app-release.apk` from https://github.com/avjinder/Minimal-Todo into `q4_mobile/`.

## Run
    python q1_duplicates.py
    python q6_simple_cipher.py
    robot --outputdir results/web q2_web
    robot --outputdir results/api q3_api      # set REQRES_API_KEY if the API returns 401/403
    robot --outputdir results/mobile q4_mobile

Jenkins: add a "Secret text" credential with ID `reqres-api-key`.

## Evidence (one PDF per test case, in results/pdf/)
    python make_evidence.py python web api
    python make_evidence.py mobile          # emulator and appium must be running
    python make_evidence.py                 # everything
Re-running a part replaces its PDF files.
