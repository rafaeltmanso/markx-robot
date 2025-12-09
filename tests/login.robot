*** Settings ***
Documentation     This is a test suite for login functionality.
Resource          ../resources/base.resource
Test Setup        Start Session
Test Teardown     Finish Session

*** Test Cases ***
Should Log In Successfully

    Do Login
    Wait Until Page Contains    Minhas tarefas    5

