=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNPT-325
 Category          : Stress Test  
 Script name       : LAN_Interface_Up_Down_Stress.robot
 Author            : Raymond 
 Date created      : 20240715
=========================================================================
*** Settings ***
Library        Collections
Resource          ../Resources/Common_Params.robot
Resource          ../Resources/Eth_Inf_Down_Up.robot
Library           ../Libraries/EnvVariablesReturnLib.py

*** Variables ***



*** Keywords ***
LAN Interface UP DOWN 500 times
    [Arguments]    ${LOOP_COUNT}
    ${ORIGINAL_LOOP_COUNT}    Set Variable    ${LOOP_COUNT}
    ${LOOP_COUNT}=    Evaluate    ${LOOP_COUNT} + 1
    #${LOOP_COUNT}=    Set Variable    101
    Log To Console    ${\n}
    FOR    ${counter}    IN RANGE    1    ${LOOP_COUNT}  
        Log To Console    \rTest Count:${counter}/${ORIGINAL_LOOP_COUNT}     no_newline=True
        ETH Interface DOWN Test
        ETH Interface UP Test
        Sleep    5
    END
    

  