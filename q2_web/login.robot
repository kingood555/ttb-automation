*** Settings ***
Library          SeleniumLibrary
Test Setup       Open Login Page
Test Teardown    Capture And Close
Library          OperatingSystem

*** Variables ***
${URL}        http://the-internet.herokuapp.com/login
${BROWSER}    headlesschrome

*** Test Cases ***
Login Success
    Submit Login    tomsmith    SuperSecretPassword!
    Message Should Be Shown    You logged into a secure area!
    Capture Evidence    1 logged in
    Click Element    css=a[href="/logout"]
    Message Should Be Shown    You logged out of the secure area!
    Location Should Contain    /login

Login Failed - Password Incorrect
    Submit Login    tomsmith    Password!
    Message Should Be Shown    Your password is invalid!

Login Failed - Username Not Found
    Submit Login    tomholland    Password!
    Message Should Be Shown    Your username is invalid!

*** Keywords ***
Capture Evidence
    [Arguments]    ${step}
    Create Directory    ${OUTPUT_DIR}${/}screenshots
    Capture Page Screenshot    ${OUTPUT_DIR}${/}screenshots${/}${TEST NAME} - ${step}.png

Capture And Close
    Run Keyword And Ignore Error    Capture Evidence    final
    Close Browser

Open Login Page
    Open Browser    ${URL}    ${BROWSER}
    Wait Until Element Is Visible    id=username

Submit Login
    [Arguments]    ${username}    ${password}
    Input Text        id=username    ${username}
    Input Password    id=password    ${password}
    Click Button      css=button[type="submit"]

Message Should Be Shown
    [Arguments]    ${message}
    Wait Until Element Contains    id=flash    ${message}
