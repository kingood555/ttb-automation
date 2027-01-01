*** Settings ***
Library          AppiumLibrary
Test Setup       Open Todo App
Test Teardown    Capture And Close
Library          OperatingSystem

*** Variables ***
${SERVER}      http://127.0.0.1:4723
${APP}         ${CURDIR}${/}app-release.apk
${PKG}         com.avjindersinghsekhon.minimaltodo
${ACTIVITY}    com.example.avjindersinghsekhon.toodle.MainActivity
${ADD}         id=${PKG}:id/addToDoItemFAB
${TITLE}       id=${PKG}:id/userToDoEditText
${SAVE}        id=${PKG}:id/makeToDoFloatingActionButton
${ITEM}        id=${PKG}:id/toDoListItemTextview
${SWITCH}      id=${PKG}:id/toDoHasDateSwitchCompat
${DATE_BOX}    id=${PKG}:id/toDoEnterDateLinearLayout
${EMPTY}       xpath=//*[contains(@text,"any todos")]

*** Test Cases ***
TC01 Empty State On First Launch
    Wait Until Element Is Visible    ${EMPTY}

TC02 Add Todo
    Add Todo    Buy milk
    Wait Until Page Contains    Buy milk

TC03 Empty Title Is Not Saved
    Open New Todo
    Click Element    ${SAVE}
    Wait Until Element Is Visible    ${ADD}      10s
    Wait Until Element Is Visible    ${EMPTY}

TC04 Edit Todo
    Add Todo    Old title
    Click Element    ${ITEM}
    Wait Until Element Is Visible    ${TITLE}
    Clear Text    ${TITLE}
    Input Text    ${TITLE}    New title
    Click Element    ${SAVE}
    Wait Until Page Contains    New title
    Page Should Not Contain Text    Old title

TC05 Delete Todo By Swipe
    Add Todo    Remove me
    Swipe Item Away
    Wait Until Element Is Visible    ${EMPTY}

TC06 Undo Delete
    Add Todo    Keep me
    Swipe Item Away
    ${undo}=    Set Variable    xpath=//*[@text="UNDO" or @text="Undo"]
    Wait Until Element Is Visible    ${undo}
    Click Element    ${undo}
    Wait Until Page Contains    Keep me

TC07 Todo Persists After Restart
    Add Todo    Persistent task
    Press Keycode    3
    Sleep    2s
    Terminate Application    ${PKG}
    Activate Application     ${PKG}
    Wait Until Page Contains    Persistent task

TC08 Reminder Switch Shows And Hides Date Fields
    Open New Todo
    Hide Keyboard
    Click Element    ${SWITCH}
    Wait Until Element Is Visible    ${DATE_BOX}
    Click Element    ${SWITCH}
    Wait Until Page Does Not Contain Element    ${DATE_BOX}

TC09 Enable Night Mode
    Open Menu Item    Settings
    Wait Until Page Contains    Night mode is off
    Click Text    Night Mode
    Wait Until Page Contains    Night mode is on

TC10 About Screen Shows Version
    Open Menu Item    About
    Wait Until Element Is Visible    id=${PKG}:id/aboutVersionTextView
    Element Should Contain Text    id=${PKG}:id/aboutVersionTextView    1.

*** Keywords ***
Capture And Close
    Run Keyword And Ignore Error    Create Directory    ${OUTPUT_DIR}${/}screenshots
    Run Keyword And Ignore Error    Capture Page Screenshot    ${OUTPUT_DIR}${/}screenshots${/}${TEST NAME} - final.png
    Close Application

Open Todo App
    Open Application    ${SERVER}    platformName=Android    appium:automationName=UiAutomator2
    ...    appium:app=${APP}    appium:appPackage=${PKG}    appium:appActivity=${ACTIVITY}
    Wait Until Element Is Visible    ${ADD}    20s

Open New Todo
    Click Element    ${ADD}
    Wait Until Element Is Visible    ${TITLE}

Add Todo
    [Arguments]    ${text}
    Open New Todo
    Input Text    ${TITLE}    ${text}
    Click Element    ${SAVE}
    Wait Until Element Is Visible    ${ADD}

Go Back To List
    Press Keycode    4
    Wait Until Element Is Visible    ${ADD}    5s

Swipe Item Away
    Wait Until Element Is Visible    ${ITEM}
    ${pos}=     Get Element Location    ${ITEM}
    ${size}=    Get Element Size        ${ITEM}
    ${y}=        Evaluate    int($pos['y'] + $size['height'] / 2)
    ${width}=    Get Window Width
    ${from}=     Evaluate    int($width * 0.9)
    ${to}=       Evaluate    int($width * 0.05)
    Swipe    start_x=${from}    start_y=${y}    end_x=${to}    end_y=${y}

Open Menu Item
    [Arguments]    ${name}
    Click Element    accessibility_id=More options
    Wait Until Page Contains    ${name}
    Click Text    ${name}
