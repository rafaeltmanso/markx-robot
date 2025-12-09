*** Settings ***
Documentation    Elements and actions for the Login Screen
Library          AppiumLibrary

*** Variables ***
${API_IP}        192.168.8.6

*** Keywords ***
Do Login
    Input Text       xpath=//*[@resource-id="apiIp"]        ${API_IP}
    Click Element    xpath=//*[@resource-id="signInButton"]
