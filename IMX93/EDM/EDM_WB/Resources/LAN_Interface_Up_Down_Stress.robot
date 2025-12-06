=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNUT-325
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
    ${LOOP_COUNT}=    Set Variable    501
    FOR    ${counter}    IN RANGE    1    ${LOOP_COUNT}  
        Log    Test Count:${LOOP_COUNT}
        LAN1 Interface DOWN Test
        LAN1 Interface UP Test
        Sleep    5
        LAN2 Interface DOWN Test
        LAN2 Interface UP Test
    END
    Log To Console  \nTest Count:${counter} completed

  