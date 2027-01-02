*** Settings ***
Documentation    TC11-TC15. Assumes the emulator clock and timezone match this computer.
...              TC12, TC13 and TC15 wait for a real notification, so each takes a few minutes.
Library          AppiumLibrary
Library          DateTime
Library          OperatingSystem
Library          String
Test Setup       Open Todo App
Test Teardown    Capture And Close

*** Variables ***
${SERVER}           http://127.0.0.1:4723
${APP}              ${CURDIR}${/}app-release.apk
${PKG}              com.avjindersinghsekhon.minimaltodo
${ACTIVITY}         com.example.avjindersinghsekhon.toodle.MainActivity
${CLOCK_24H}        ${False}
${ADD}              id=${PKG}:id/addToDoItemFAB
${TITLE}            id=${PKG}:id/userToDoEditText
${SAVE}             id=${PKG}:id/makeToDoFloatingActionButton
${SWITCH}           id=${PKG}:id/toDoHasDateSwitchCompat
${TIME_FIELD}       id=${PKG}:id/newTodoTimeEditText
${REMINDER_TEXT}    id=${PKG}:id/newToDoDateTimeReminderTextView
${REMOVE}           id=${PKG}:id/toDoReminderRemoveButton
${SNOOZE_DONE}      id=${PKG}:id/toDoReminderDoneMenuItem
${ITEM_TIME}        id=${PKG}:id/todoListItemTimeTextView
${EMPTY}            xpath=//*[contains(@text,"any todos")]

*** Test Cases ***
TC11 Past Reminder Time Shows Warning
    Open Reminder Form    Past task
    Set Reminder Time    -5 minutes
    Element Should Contain Text    ${REMINDER_TEXT}    in the past

TC12 Reminder Notification Is Shown
    Create Reminder And Open Notifications    Notify me

TC13 Remove Todo From Reminder Screen
    Create Reminder And Open Notifications    Remove later
    Wait Until Keyword Succeeds    30s    2s    Click Element    xpath=//*[@text="Remove later"]
    Wait Until Element Is Visible    ${REMOVE}
    Click Element    ${REMOVE}
    Sleep    3s
    Activate Application    ${PKG}
    Wait Until Element Is Visible    ${EMPTY}

TC14 Reorder Todos By Drag And Drop
    Add Todo    First task
    Add Todo    Second task
    Order Should Be    First task    Second task
    ${from}=    Get Element Location    xpath=//*[@text="First task"]
    ${to}=      Get Element Location    xpath=//*[@text="Second task"]
    &{args}=    Evaluate    {"startX": $from["x"] + 50, "startY": $from["y"] + 10, "endX": $to["x"] + 50, "endY": $to["y"] + 150, "speed": 500}
    Execute Script    mobile: dragGesture    &{args}
    Sleep    1s
    Order Should Be    Second task    First task
    Press Keycode    3
    Sleep    2s
    Terminate Application    ${PKG}
    Activate Application     ${PKG}
    Wait Until Page Contains    Second task
    Order Should Be    Second task    First task

TC15 Snooze Reminder
    Create Reminder And Open Notifications    Snooze me
    Wait Until Keyword Succeeds    30s    2s    Click Element    xpath=//*[@text="Snooze me"]
    Wait Until Element Is Visible    ${SNOOZE_DONE}
    Click Element    ${SNOOZE_DONE}
    Sleep    3s
    Activate Application    ${PKG}
    Wait Until Page Contains    Snooze me
    Page Should Contain Element    ${ITEM_TIME}

*** Keywords ***
Open Todo App
    Open Application    ${SERVER}    platformName=Android    appium:automationName=UiAutomator2
    ...    appium:app=${APP}    appium:appPackage=${PKG}    appium:appActivity=${ACTIVITY}
    ...    appium:newCommandTimeout=${600}
    # Home closes a notification shade left open by the previous test
    Press Keycode    3
    Sleep    1s
    Activate Application    ${PKG}
    Wait Until Element Is Visible    ${ADD}    20s

Capture And Close
    Run Keyword And Ignore Error    Create Directory    ${OUTPUT_DIR}${/}screenshots
    Run Keyword And Ignore Error    Capture Page Screenshot    ${OUTPUT_DIR}${/}screenshots${/}${TEST NAME} - final.png
    Run Keyword And Ignore Error    Press Keycode    3
    Close Application

Add Todo
    [Arguments]    ${text}
    Click Element    ${ADD}
    Wait Until Element Is Visible    ${TITLE}
    Input Text    ${TITLE}    ${text}
    Click Element    ${SAVE}
    Wait Until Element Is Visible    ${ADD}

Open Reminder Form
    [Arguments]    ${text}
    Click Element    ${ADD}
    Wait Until Element Is Visible    ${TITLE}
    Input Text    ${TITLE}    ${text}
    Run Keyword And Ignore Error    Hide Keyboard
    Click Element    ${SWITCH}
    Wait Until Element Is Visible    ${TIME_FIELD}

Set Reminder Time
    [Documentation]    Types the time into the picker, which accepts number keys.
    [Arguments]    ${offset}
    ${now}=       Get Current Date
    ${target}=    Add Time To Date    ${now}    ${offset}    result_format=datetime
    IF    ${CLOCK_24H}
        ${digits}=    Evaluate    $target.strftime("%H%M")
    ELSE
        ${digits}=    Evaluate    str(int($target.strftime("%I"))) + $target.strftime("%M")
    END
    Click Element    ${TIME_FIELD}
    Sleep    1s
    @{keys}=    Split String To Characters    ${digits}
    FOR    ${digit}    IN    @{keys}
        ${code}=    Evaluate    7 + int($digit)
        Press Keycode    ${code}
    END
    IF    not ${CLOCK_24H}
        ${ampm}=    Evaluate    29 if $target.hour < 12 else 44
        Press Keycode    ${ampm}
    END
    Click Element    xpath=//*[@text="OK" or @text="Ok"]
    Wait Until Element Is Visible    ${REMINDER_TEXT}

Create Reminder And Open Notifications
    [Arguments]    ${text}
    Open Reminder Form    ${text}
    Set Reminder Time    2 minutes
    Click Element    ${SAVE}
    Wait Until Element Is Visible    ${ADD}
    Press Keycode    3
    Open Notifications
    # Android may delay this alarm, so allow more than the 2 minutes
    Wait Until Keyword Succeeds    5 min    3s    Element Should Be Visible    xpath=//*[@text="${text}"]
    # Let the shade finish moving before anything taps it
    Sleep    3s

Order Should Be
    [Arguments]    ${upper}    ${lower}
    ${a}=    Get Element Location    xpath=//*[@text="${upper}"]
    ${b}=    Get Element Location    xpath=//*[@text="${lower}"]
    Should Be True    ${a}[y] < ${b}[y]    ${upper} is not above ${lower}
