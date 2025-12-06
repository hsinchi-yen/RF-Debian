=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT-215_enahnced_check
 Category          : System Test 
 Script name       : Power_Cycle_test.robot
 Author            : Lance
 Purpose           : Power Cycle test for Debian based system
 Date created      : 20250616
=========================================================================

*** Settings ***
Resource        ../Resources/Common_Params.robot

*** Variables ***
${FORMAT}        epoch
${TIME_FORMAT}   %Y-%m-%d %H:%M:%S 
${BOOT_UP_TIME_SPEC}   60
${PWR_DOWN_KEYWORD}    reboot: Power down

*** Keywords ***
Power Cycle And Relogin
   #Device OFF
   Device GPP-1326 OFF

   Sleep    1.5

   ${initial_time}=    Get Time    ${FORMAT}
   Log    ${initial_time}
   #Device ON
   Device GPP-1326 ON
   ${bootlog}=    SerialLibrary.Read Until     ${LOGIN_PROMPT} 
   Log        ${bootlog}
   ${is_login}=    Run Keyword And Return Status    Should Contain    ${bootlog}   ${LOGIN_PROMPT}

    IF    ${is_login} == $True
        # login to device
        SerialLibrary.Write Data    ${Debian_ACC}${\n}
        Sleep    2
        ${loginlog}=    SerialLibrary.Read All Data    UTF-8
        Log    ${loginlog}
        Run Keyword And Continue On Failure    Should Contain    ${loginlog}    ${Debian_TERMINATOR}
        ${final_time}=    Get Time    ${FORMAT}
        Log    ${final_time}
    ELSE
        Log    Fail to enter Login prompt
        ${final_time}=    Get Time    ${FORMAT}
        Log    ${final_time}
    END
    # Minus 2 seconds to account for the time taken to send the login command and receive the response
    # This is to ensure that the time difference is accurate
    # and does not include the time taken for the login process.
    ${time_diff}=    Evaluate    ${final_time} - ${initial_time} -2
    Log    Time difference: ${time_diff} seconds.

    ${time_diff}=    Convert To Integer    ${time_diff}
    Should Be True    ${time_diff} <= ${BOOT_UP_TIME_SPEC}
    
    # Add buffer tiem to ensure the debian desktop is fully loaded
    Sleep    20

