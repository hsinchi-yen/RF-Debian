=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNPT-208_enahnced_check
 Category          : Stress Test  
 Script name       : SW_reboot_full_device_rev2.robot
 Author            : Raymond 
 Date created      : 20241230
=========================================================================

*** Settings ***
Resource        ../Resources/Common_Params.robot

*** Variables ***



*** Keywords ***
Full device reboot 
    [Arguments]    ${LOOP_COUNT}
    ${ORIGINAL_LOOP_COUNT}    Set Variable    ${LOOP_COUNT}
    ${LOOP_COUNT}=    Evaluate    ${LOOP_COUNT} + 1
    #${LOOP_COUNT}=    Set Variable    11
   
    FOR    ${counter}    IN RANGE    1    ${LOOP_COUNT}
        #Log To Console  \r================Test Count:${counter}/${LOOP_COUNT}================    no_newline=True
        
        Log To Console    \rTest Count:${counter}/${ORIGINAL_LOOP_COUNT}     no_newline=True
        
   
        FOR    ${item}    IN    @{TEST_ITEMS}
        Log    \n########### Checking ${item} device ###########    console=${DEBUG_LOG}
        Run Keyword And Continue On Failure    Full_Device_Power_ON_OFF_Test_rev4.${item} Detect 
        Sleep    3 
        END
        
        Log     \n System reboot ......\n    console=${DEBUG_LOG}
        SerialLibrary.Write Data    sudo reboot\n

        Full_Device_Power_ON_OFF_Test_rev4.Booting time record and wait for login     
        Sleep    10
    
    END  
    Log To Console    ${\n}
    Full_Device_Power_ON_OFF_Test_rev4.Print Final Results    ${ORIGINAL_LOOP_COUNT}
   
    