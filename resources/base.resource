*** Settings ***
Documentation     This is a base resource file for common keywords and settings.
Library           AppiumLibrary
Library           ${EXECDIR}/resources/libs/mongo.py
Resource          screens/login.resource
Resource          screens/tasks.resource

*** Keywords ***
Start Session
    Open Application    http://localhost:4723
    ...    automationName=uiautomator2
    ...    platformName=Android
    ...    deviceName=Emulator
    ...    udid=emulator-5554
    ...    autoGrantPermissions=true
    ...    app=${EXECDIR}/apps/markx.apk

    # Ensure the app is ready for interaction
    Wait Until Page Contains    Endereço IP da Api    10

Finish Session
    Capture Page Screenshot
    Close Application
