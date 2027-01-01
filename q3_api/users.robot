*** Settings ***
Library        RequestsLibrary
Library        Collections
Library        OperatingSystem
Suite Setup    Create Reqres Session

*** Variables ***
${BASE_URL}    https://reqres.in
${API_KEY}     %{REQRES_API_KEY=}

*** Test Cases ***
Get User Profile Success
    ${response}=    GET On Session    reqres    /api/users/12    expected_status=any
    Save Evidence    ${response}
    Status Should Be    200    ${response}
    ${user}=    Set Variable    ${response.json()}[data]
    Should Be Equal As Integers    ${user}[id]    12
    Should Be Equal    ${user}[email]         rachel.howell@reqres.in
    Should Be Equal    ${user}[first_name]    Rachel
    Should Be Equal    ${user}[last_name]     Howell
    Should Be Equal    ${user}[avatar]        https://reqres.in/img/faces/12-image.jpg

Get User Profile Not Found
    ${response}=    GET On Session    reqres    /api/users/1234    expected_status=any
    Save Evidence    ${response}
    Status Should Be    404    ${response}
    Should Be Empty    ${response.json()}

*** Keywords ***
Save Evidence
    [Arguments]    ${response}
    Create File    ${OUTPUT_DIR}${/}evidence${/}${TEST NAME}.txt
    ...    GET ${response.url}\nStatus: ${response.status_code}\nBody: ${response.text}

Create Reqres Session
    ${headers}=    Create Dictionary    Accept=application/json
    IF    $API_KEY
        Set To Dictionary    ${headers}    x-api-key=${API_KEY}
    END
    Create Session    reqres    ${BASE_URL}    headers=${headers}
