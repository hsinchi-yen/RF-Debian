=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNPT-215_enahnced_check
 Category          : Stress Test  
 Script name       : Full_Device_Power_ON_OFF_Test_rev4.robot
 Author            : Raymond 
 Date created      : 20250424
=========================================================================
revised date: 20250307     Raymond
--Rewrote the checking function and print results by list of items
revised date: 20250424     Raymond
--Added LTE device checking and show html table for the final result
*** Settings ***
Resource        ../Resources/Common_Params.robot

*** Variables ***
${Touch_SUCCESS_COUNT}       ${0}
${Touch_FAILURE_COUNT}       ${0}
${BT_SUCCESS_COUNT}          ${0}
${BT_FAILURE_COUNT}          ${0}
${WIFI_SUCCESS_COUNT}        ${0}
${WIFI_FAILURE_COUNT}        ${0}
${LAN1_SUCCESS_COUNT}        ${0}
${LAN1_FAILURE_COUNT}        ${0}
${LAN2_SUCCESS_COUNT}        ${0}
${LAN2_FAILURE_COUNT}        ${0}
${USB_INITIAL_DEVICE_COUNT}      0
${USB_SUCCESS_COUNT}         ${0}
${USB_FAILURE_COUNT}         ${0}
${AUDIO_SUCCESS_COUNT}       ${0}
${AUDIO_FAILURE_COUNT}       ${0}
${Camera1_SUCCESS_COUNT}      ${0}
${Camera1_FAILURE_COUNT}      ${0}
${Camera2_SUCCESS_COUNT}      ${0}
${Camera2_FAILURE_COUNT}      ${0}
${NVME_INITIAL_DEVICE_COUNT}      0
${NVME_SUCCESS_COUNT}        ${0}
${NVME_FAILURE_COUNT}        ${0}
${LTE_SUCCESS_COUNT}        ${0}
${LTE_FAILURE_COUNT}        ${0}

# Device Interface Variables are baseboard dependent, Adjust accordingly
@{TEST_ITEMS}    
#...    Touch    
...    LAN1      
#...    LAN2  
...    WIFI
...    BT  
...    USB     
...    Audio    
...    Camera1
...    Camera2
...    NVME
#...    LTE

#CSI bus ID for camera
${CSI1_BUS_ID}    1-0048
${CSI2_BUS_ID}    4-0048

*** Keywords ***
Full device ON OFF 
    [Arguments]    ${LOOP_COUNT}
    ${ORIGINAL_LOOP_COUNT}    Set Variable    ${LOOP_COUNT}
    ${LOOP_COUNT}=    Evaluate    ${LOOP_COUNT} + 1
    #${LOOP_COUNT}=    Set Variable     31

    FOR    ${counter}    IN RANGE    1    ${LOOP_COUNT}
        #Log To Console  \r================Test Count:${counter}/${LOOP_COUNT}================    no_newline=True
        Bracketed Paste Mode Check
        Log To Console    \rTest Count:${counter}/${ORIGINAL_LOOP_COUNT}     no_newline=True
       
        FOR    ${item}    IN    @{TEST_ITEMS}
        Log    \n########### Checking ${item} device ###########    console=${DEBUG_LOG}
        Run Keyword And Continue On Failure    ${item} Detect 
        #Run Keyword    ${item} Detect 
        Sleep    3 
        END
        #Power ON OFF
        Log     \n System POWER OFF ......\n    console=${DEBUG_LOG}
        #Device OFF
        Device GPP-1326 OFF
        Sleep    3
        #Device ON
        Device GPP-1326 ON
        Log     \n System POWER ON ......\n    console=${DEBUG_LOG}
        Booting time record and wait for login
        Sleep    15

    END  
    Log To Console    ${\n}
    Print Final Results    ${ORIGINAL_LOOP_COUNT}
    
    
Booting time record and wait for login
    ${BOOT_TIMEOUT}    Set Variable    180
    ${RETRY_INTERVAL}    Set Variable    3
    ${total_retry_time}    Set Variable    0
    ${start_time}=    Get Time    epoch
    ${end_time}=    Evaluate    ${start_time} + ${BOOT_TIMEOUT}

    WHILE    True
        ${current_time}=    Get Time    epoch
        
        ${is_timeout}=    Evaluate    $current_time > $end_time
        IF    ${is_timeout}
        
            Fail    Timeout: system boot should within ${BOOT_TIMEOUT} seconds
        END

        ${bootlog}=    SerialLibrary.Read Until    ${LOGIN_PROMPT}
        Log    ${bootlog}
        ${is_login}=    Run Keyword And Return Status    Should Contain    ${bootlog}    ${LOGIN_PROMPT}

        IF    ${is_login}
            Log    \n${bootlog}    console=${DEBUG_LOG}
            Log    \nlogin to prompt mode    console=${DEBUG_LOG}
            SerialLibrary.Write Data    debian\n 
            ${loginglog}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Sleep    0.5
            ${current_time}=    Get Time    epoch
            ${pure_boot_time}=    Evaluate    ${current_time} - ${start_time}

            Log     System boot time: ${pure_boot_time} seconds    console=${DEBUG_LOG}   
            Log     System login successfully\n    console=${DEBUG_LOG}
            RETURN    ${pure_boot_time}
        ELSE
            # Read until timeout after 1 minute, if system did not enter it will timeout after 3 minutes
            ${total_retry_time}=    Evaluate    ${total_retry_time} + ${RETRY_INTERVAL}
            Log    Not yet to Login. Retry after ${RETRY_INTERVAL} seconds...    console=${DEBUG_LOG}
        END
        Sleep    ${RETRY_INTERVAL}
    END

#Show text result version
Old_Print Final Results
    [Arguments]    ${ORIGINAL_LOOP_COUNT}
    FOR    ${item}    IN    @{TEST_ITEMS}
        ${fail_var}    Set Variable    ${${item}_FAILURE_COUNT}
        ${pass_var}    Set Variable    ${${item}_SUCCESS_COUNT}

        IF    ${fail_var} > 0
            Log To Console    ${item} Final Result: FAIL (${fail_var}/${ORIGINAL_LOOP_COUNT})
        ELSE
            Log To Console    ${item} Final Result: PASS (${pass_var}/${ORIGINAL_LOOP_COUNT})
        END
        Log    PASS COUNT: ${pass_var}    console=${DEBUG_LOG}
        Log    FAIL COUNT: ${fail_var}    console=${DEBUG_LOG}
        Log To Console    ==============================
    END

#Show HTML table version
Print Final Results
    [Arguments]    ${ORIGINAL_LOOP_COUNT}

    #Create HTML Table
    ${table}=    Create List
    Append To List    ${table}    <table border="1" style="border-collapse:collapse;text-align:center;">
    Append To List    ${table}    <tr><th>Devices</th><th>PASS</th><th>FAIL</th><th>Final Result</th></tr>

    FOR    ${item}    IN    @{TEST_ITEMS}
        ${fail_var}=    Set Variable    ${${item}_FAILURE_COUNT}
        ${pass_var}=    Set Variable    ${${item}_SUCCESS_COUNT}
        Run Keyword If    ${fail_var} > 0
        ...    Log To Console    ${item} Final Result: FAIL (${fail_var}/${ORIGINAL_LOOP_COUNT})
        Run Keyword If    ${fail_var} == 0
        ...    Log To Console    ${item} Final Result: PASS (${pass_var}/${ORIGINAL_LOOP_COUNT})
        

        ${result}=    Run Keyword If    ${fail_var} > 0    Set Variable    FAIL    ELSE    Set Variable    PASS

        Log    PASS COUNT: ${pass_var}    console=${DEBUG_LOG}
        Log    FAIL COUNT: ${fail_var}    console=${DEBUG_LOG}
        Log To Console    ==============================

        # Indicated PASS FAIL color 
        ${colored_result}=    Run Keyword If    '${result}' == 'PASS'
        ...    Set Variable    <span style="color:green"><b>PASS</b></span>
        ...    ELSE
        ...    Set Variable    <span style="color:red"><b>FAIL</b></span>
        
        # Append result to table for each device
        ${row}=    Catenate
        ...    <tr><td>${item}</td><td>${pass_var}</td><td>${fail_var}</td><td>${colored_result}</td></tr>
        Append To List    ${table}    ${row}
    END

    Append To List    ${table}    </table>
    ${html_table}=    Catenate    SEPARATOR=\n    @{table}
    Log    ${html_table}    html=True    
Touch Detect
    ${current_success}=    Get Variable Value    ${Touch_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${Touch_FAILURE_COUNT}    ${0}
    ${touch_msg}=    Set Variable    Touch Screen
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    evtest&${\n}
    #Sleep    1
    #${result}=    SerialLibrary.Read All Data    UTF-8
    ${result}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}    
    ${RE_PID}=       Get Regexp Matches    ${result}            \\[\\d+\]\\s+(\\d+)    1
    ${touch_PID}=    Get From List    ${RE_PID}       0
    SerialLibrary.Write Data    kill -9 ${touch_PID}${\n}
    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    # ${result}=    SerialLibrary.Read Until     Select the device  
    Log    ${result}    console=${DEBUG_LOG}
    ${found_in_var}=    Run Keyword And Return Status    Should Contain     ${result}    ${touch_msg}
    # SerialLibrary.Write Data    ${\n}
    #Sleep    1
    #SerialLibrary.Read Until    ${Debian_TERMINATOR}
    
    IF    ${found_in_var}
            Log     Touch Screen is detected\n    console=${DEBUG_LOG} 
            ${current_success}=    Evaluate    ${current_success} + 1
            Set Test Variable     ${Touch_SUCCESS_COUNT}    ${current_success}
            Log     --->Touch PASS COUNT : ${Touch_SUCCESS_COUNT}    console=${DEBUG_LOG}
             
    ELSE
            Log    Touch Screen is not detected    console=${DEBUG_LOG}
            ${current_fail}=    Evaluate    ${current_fail} + 1
            Set Test Variable     ${Touch_FAILURE_COUNT}    ${current_fail}
            Log     --->Touch FAIL COUNT : ${Touch_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
            Fail    Touch Screen is not detected\n
             
    END
BT Detect 
    ${current_success}=    Get Variable Value    ${BT_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${BT_FAILURE_COUNT}    ${0}
    ${BT_INF_STRING}    Set Variable      ${BT_INF}: 
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    hciconfig ${BT_INF}\n
    ${kernel_op_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${kernel_op_log}    console=${DEBUG_LOG}

    ${found_in_var}=    Run Keyword And Return Status    Should Contain    ${kernel_op_log}    ${BT_INF_STRING} 

    IF    ${found_in_var}
        Log     ${BT_INF} is detected\n    console=${DEBUG_LOG} 
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${BT_SUCCESS_COUNT}    ${current_success}
        Log    --->BT PASS COUNT : ${BT_SUCCESS_COUNT}    console=${DEBUG_LOG}
    ELSE
        Log     ${BT_INF} is not detected    console=${DEBUG_LOG}
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${BT_FAILURE_COUNT}    ${current_fail}
        Log    --->BT FAIL COUNT : ${BT_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
        Fail    ${BT_INF} is not detected\n
    END
WIFI Detect 
    Run Keyword And Continue On Failure    WIFI_Stress_12H.WIFI Connection Check    
    ${current_success}=    Get Variable Value    ${WIFI_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${WIFI_FAILURE_COUNT}    ${0}
    ${WLAN_INF_STRING}    Set Variable      ${WIFI_INF}: flags
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    ifconfig ${WIFI_INF}\n
    ${kernel_op_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}

    Log       \n${kernel_op_log}    console=${DEBUG_LOG}

    ${found_in_var}=    Run Keyword And Return Status    Should Contain    ${kernel_op_log}    ${WLAN_INF_STRING} 

    IF    ${found_in_var}
        Log     ${WIFI_INF} is detected\n     console=${DEBUG_LOG} 
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${WIFI_SUCCESS_COUNT}    ${current_success}
        Log     --->WIFI PASS COUNT : ${WIFI_SUCCESS_COUNT}     console=${DEBUG_LOG} 
    ELSE
        Log    ${WIFI_INF} is not detected     console=${DEBUG_LOG} 
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${WIFI_FAILURE_COUNT}    ${current_fail}
        Log     --->WIFI FAIL COUNT : ${WIFI_FAILURE_COUNT}     level=WARN    console=${DEBUG_LOG} 
        Fail    ${WIFI_INF} is not detected\n
    END
   


 LAN1 Detect
    ${current_success}=    Get Variable Value    ${LAN1_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${LAN1_FAILURE_COUNT}    ${0}
    ${ETH_INF_STRING}    Set Variable      ${ETH_INF}: flags
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    ifconfig ${ETH_INF}\n
    ${kernel_op_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log      \n${kernel_op_log}     console=${DEBUG_LOG} 

    ${found_in_var}=    Run Keyword And Return Status    Should Contain    ${kernel_op_log}    inet

    IF    ${found_in_var}
        Log     ${ETH_INF} is detected\n     console=${DEBUG_LOG} 
        #Check for speed 1000Mb
        SerialLibrary.Write Data    sudo ethtool ${ETH_INF} | grep Speed${\n}
        #Sleep    2
        #${set_1000_log}=    SerialLibrary.Read All Data     UTF-8  
        ${set_1000_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Should Contain    ${set_1000_log}    1000Mb/s
        
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${LAN1_SUCCESS_COUNT}    ${current_success}
        Log    --->LAN1 PASS COUNT : ${LAN1_SUCCESS_COUNT}     console=${DEBUG_LOG} 
    ELSE
        Log     ${ETH_INF} is not detected\n     console=${DEBUG_LOG} 
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${LAN1_FAILURE_COUNT}    ${current_fail}
        Log      --->LAN1 FAIL COUNT : ${LAN1_FAILURE_COUNT}     level=WARN    console=${DEBUG_LOG} 
        Fail    ${ETH_INF} is not detected\n  
        
        #Log     ${ETH1_INF} is not detected\n   console=yes
        #Run Keyword And Continue On Failure    Should Contain    ${kernel_op_log}    ${ETH_INF_STRING} 
    END

#This is commented out for now, due to the EDM-G-WB only has one LAN port
# LAN2 Detect
#     ${current_success}=    Get Variable Value    ${LAN2_SUCCESS_COUNT}    ${0}
#     ${current_fail}=    Get Variable Value    ${LAN2_FAILURE_COUNT}    ${0}
#     ${ETH_INF_STRING}    Set Variable      ${ETH2_INF}: flags
#     Reset Input Buffer
#     Reset Output Buffer
#     Sleep    1
#     SerialLibrary.Write Data    ifconfig ${ETH2_INF}\n
#     ${kernel_op_log}=    SerialLibrary.Read Until    ${TERMINATOR}
#     Log       \n${kernel_op_log}    console=${DEBUG_LOG} 

#     ${found_in_var}=    Run Keyword And Return Status    Should Contain    ${kernel_op_log}    inet

#     IF    ${found_in_var}
#         Log     ${ETH2_INF} is detected\n    console=${DEBUG_LOG}
#         ${current_success}=    Evaluate    ${current_success} + 1
#         Set Test Variable     ${LAN2_SUCCESS_COUNT}    ${current_success}
#         Log     --->LAN2 PASS COUNT : ${LAN2_SUCCESS_COUNT}    console=${DEBUG_LOG} 
#     ELSE
#         Log     ${ETH2_INF} is not detected\n    console=${DEBUG_LOG} 
#         ${current_fail}=    Evaluate    ${current_fail} + 1
#         Set Test Variable     ${LAN2_FAILURE_COUNT}    ${current_fail}
#         Log     --->LAN2 FAIL COUNT : ${LAN2_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
#         Fail    ${ETH2_INF} is not detected\n  
#     END  

USB Detect
    ${current_success}=    Get Variable Value    ${USB_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${USB_FAILURE_COUNT}    ${0}
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    sudo fdisk -l | grep /dev/sd | grep Disk | cut -d ':' -f1 | cut -d ' ' -f2 | sort | wc -l${\n}
    #Sleep    1
    #${result1}=    Read All Data   UTF-8
    ${result1}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${RE_result1}=    Get Regexp Matches    ${result1}    \\b\\d\\b     # get devices under 10 
    ${dev_count}=      Get From List    ${RE_result1}    0
    
    Log     \nCurrent Device Count: ${dev_count}    console=${DEBUG_LOG}
    SerialLibrary.Write Data    sudo fdisk -l | grep /dev/sd | grep Disk | cut -d ':' -f1 | cut -d ' ' -f2 | sort${\n}
    #Sleep    1
    #${result2}=    Read All Data   UTF-8
    ${result2}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${RE_result2}=    Get Regexp Matches    ${result2}    \\/dev\\/sd[a-z]
    log    Found Devices:${RE_result2}    
  
    
    FOR    ${device}    IN    @{RE_result2}
        SerialLibrary.Write Data    sudo udevadm info --query=all --name=${device} | grep "ID_VENDOR=" | sed 's/E: ID_//g'${\n}
        #    Sleep    1
        ${vendor_info}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        @{lines}=    Split To Lines    ${vendor_info}
        ${vendor_info}=      Get From List    ${lines}    -2
        Set Global Variable    ${vendor_info}
        Set Global Variable    ${device}
         
        Log     ${vendor_info} ====> ${device}     console=${DEBUG_LOG}     
    END

    IF    ${USB_INITIAL_DEVICE_COUNT} == 0
        Set Suite Variable    ${USB_INITIAL_DEVICE_COUNT}    ${dev_count}
        Log     Initial device count recorded: ${USB_INITIAL_DEVICE_COUNT}    console=${DEBUG_LOG}
        
    END

    # IF    ${dev_count} != ${USB_INITIAL_DEVICE_COUNT}
    #     Log   USB Device Lost!! Device Count:${dev_count} not equal Initial device count :${USB_INITIAL_DEVICE_COUNT}    console=${DEBUG_LOG}
        
    #     ${current_fail}=    Evaluate    ${current_fail} + 1
    #     Set Test Variable     ${USB_FAILURE_COUNT}    ${current_fail}
    #     Log     --->USB FAIL COUNT : ${USB_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
    #     Fail    USB Device Lost!! Please check
    
    
    # new added when no USB device connected output warning message
    IF    ${dev_count} == 0 and ${USB_INITIAL_DEVICE_COUNT} == 0
        Log    No USB device connected. Please check !!    level=WARN    console=${DEBUG_LOG}
    ELSE IF    ${dev_count} != ${USB_INITIAL_DEVICE_COUNT}
    
        Log    USB Device Lost!! Device Count:${dev_count} not equal Initial device count :${USB_INITIAL_DEVICE_COUNT}    console=${DEBUG_LOG}
        
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${USB_FAILURE_COUNT}    ${current_fail}
        Log     --->USB FAIL COUNT : ${USB_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
        Fail    USB Device Lost!! Please check
   
    ELSE 
        
        Log    Device Count: ${dev_count} = Initial device count : ${USB_INITIAL_DEVICE_COUNT} , Matched!!    console=${DEBUG_LOG}
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${USB_SUCCESS_COUNT}    ${current_success}
        Log     --->USB PASS COUNT : ${USB_SUCCESS_COUNT}    console=${DEBUG_LOG}
        Sleep    1
    END

Audio Detect
    ${current_success}=    Get Variable Value    ${AUDIO_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${AUDIO_FAILURE_COUNT}    ${0}
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    SerialLibrary.Write Data    aplay -l${\n}
        ${log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${log}    console=${DEBUG_LOG}    
        

        ${found_in_var}=    Run Keyword And Return Status    Should Contain    ${log}    ${SND_CARD_DEV} 
        # ${cardid_1st}    ${_}=    Sound Card ID Checker
        
        # IF    "${cardid_1st}"   
        IF    ${found_in_var}   
               Log    \nAudio device is detected\n    console=${DEBUG_LOG}  
               ${current_success}=    Evaluate    ${current_success} + 1
               Set Test Variable     ${AUDIO_SUCCESS_COUNT}    ${current_success}
               Log     --->AUDIO PASS COUNT : ${AUDIO_SUCCESS_COUNT}    console=${DEBUG_LOG}
                                
        ELSE
               Log     \nAUDIO is not detected    console=${DEBUG_LOG}
               ${current_fail}=    Evaluate    ${current_fail} + 1
               Set Test Variable     ${AUDIO_FAILURE_COUNT}    ${current_fail}
               Log      --->AUDIO FAIL COUNT : ${AUDIO_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
               Sleep    1
               SerialLibrary.Write Data    dmesg -T\n 
               ${dmesg_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
               Log    ${dmesg_log}
               Run Keyword And Continue On Failure    Should Not Contain    ${dmesg_log}    i2c: Error check busy bus
               Run Keyword And Continue On Failure    Should Contain    ${log}    ${SND_CARD_DEV}
               Fail    \nAUDIO is not detected\n 
        END
Camera1 Detect
    #Check Camera Device exist or not 
        ${current_success}=    Get Variable Value    ${Camera1_SUCCESS_COUNT}    ${0}
        ${current_fail}=    Get Variable Value    ${Camera1_FAILURE_COUNT}    ${0}
        Reset Input Buffer
        Reset Output Buffer
        Sleep    1
        SerialLibrary.Write Data    dmesg | grep ${CSI1_BUS_ID} | grep 'Product:TE' | cut -d',' -f1 | sed 's/.*Product: *//'${\n}
        #Sleep    1
        ${result}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${camera_match}=    Get Regexp Matches   ${result}    TEV[A-Z]\-AR\\d+

        IF    ${camera_match} 
              ${camera_info}=    Set Variable    ${camera_match[0]}  
               Log    \nCamera device is detected:${camera_info}     console=${DEBUG_LOG} 
               ${current_success}=    Evaluate    ${current_success} + 1
               Set Test Variable     ${Camera1_SUCCESS_COUNT}    ${current_success}
               Log     --->Camera PASS COUNT : ${Camera1_SUCCESS_COUNT}     console=${DEBUG_LOG} 
               Sleep    1
               
        ELSE
               Log to console    Camera is not detected\n
               ${current_fail}=    Evaluate    ${current_fail} + 1
               Set Test Variable     ${Camera_FAILURE_COUNT}    ${current_fail}
               Log      --->Camera FAIL COUNT : ${Camera_FAILURE_COUNT}     level=WARN    console=${DEBUG_LOG} 
               Sleep    1
               SerialLibrary.Write Data    dmesg -T${\n}
               ${dmesg_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
               Log    ${dmesg_log}     console=${DEBUG_LOG} 
               Run Keyword And Continue On Failure    Should Not Contain    ${dmesg_log}    Failed to read from register
               Fail     Camera is not detected\n 
        END

Camera2 Detect
    #Check Camera Device exist or not 
        ${current_success}=    Get Variable Value    ${Camera2_SUCCESS_COUNT}    ${0}
        ${current_fail}=    Get Variable Value    ${Camera2_FAILURE_COUNT}    ${0}
        Reset Input Buffer
        Reset Output Buffer
        Sleep    1
        SerialLibrary.Write Data    dmesg | grep ${CSI2_BUS_ID} | grep 'Product:TE' | cut -d',' -f1 | sed 's/.*Product: *//'${\n}
        #Sleep    1
        ${result}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${camera_match}=    Get Regexp Matches   ${result}    TEV[A-Z]\-AR\\d+

        IF    ${camera_match} 
              ${camera_info}=    Set Variable    ${camera_match[0]}  
               Log    \nCamera device is detected:${camera_info}     console=${DEBUG_LOG} 
               ${current_success}=    Evaluate    ${current_success} + 1
               Set Test Variable     ${Camera2_SUCCESS_COUNT}    ${current_success}
               Log     --->Camera PASS COUNT : ${Camera2_SUCCESS_COUNT}     console=${DEBUG_LOG} 
               Sleep    1
               
        ELSE
               Log to console    Camera is not detected\n
               ${current_fail}=    Evaluate    ${current_fail} + 1
               Set Test Variable     ${Camera2_FAILURE_COUNT}    ${current_fail}
               Log      --->Camera FAIL COUNT : ${Camera2_FAILURE_COUNT}     level=WARN    console=${DEBUG_LOG} 
               Sleep    1
               SerialLibrary.Write Data    dmesg -T${\n} 
               ${dmesg_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
               Log    ${dmesg_log}     console=${DEBUG_LOG} 
               Run Keyword And Continue On Failure    Should Not Contain    ${dmesg_log}    Failed to read from register
               Fail     Camera is not detected\n 
        END

NVME Detect
    ${current_success}=    Get Variable Value    ${NVME_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${NVME_FAILURE_COUNT}    ${0}
    Reset Input Buffer
    Reset Output Buffer
    Sleep    1
    #To find nvme device count
    Seriallibrary.Write Data    sudo fdisk -l | grep /dev/nvme | grep Disk | cut -d ':' -f1 | cut -d ' ' -f2 | sort | wc -l${\n}
    #Sleep    1
    ${result1}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${RE_result}=    Get Regexp Matches    ${result1}    \\b\\d\\b      # get devices under 10
    ${dev_count}=    Get From List    ${RE_result}    0
    
    Log    \nCurrent NVMe Device Count: ${dev_count}\n    console=${DEBUG_LOG}
    #To find nvme device 
    Seriallibrary.Write Data    sudo fdisk -l | grep /dev/nvme | grep Disk | cut -d ':' -f1 | cut -d ' ' -f2 | sort${\n}
    #Sleep    1
    ${result2}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${RE_devlist}=    Get Regexp Matches    ${result2}    \\/dev\\/nvme\\dn\\d
    Log    Found NVMe Devices: ${RE_devlist}
    
  
    #To find nvme device name from nvme device 
    FOR    ${nvme_dev}    IN    @{RE_devlist}

        #Get nvme device model 
        Seriallibrary.Write Data    fdisk -l 2>/dev/null | grep -A1 "Disk ${nvme_dev}:" | awk -v dev="${nvme_dev}" '/Disk / && $2 ~ dev ":" {size=$3 " " $4; gsub(",", "", size)} /Disk model:/ {model=$3} END {print model, "(" size ")"}'${\n}
        #Sleep    1
        ${dev_info}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        @{lines}=    Split To Lines    ${dev_info}
        ${dev_info}=      Get From List    ${lines}    -2

        #Get nvme pcie ID 
        SerialLibrary.Write Data    pcie_path=$(sudo readlink -f /sys/class/block/$(basename ${nvme_dev})/device)${\n}
        SerialLibrary.Write Data    pcie_addr=$(echo "$pcie_path" | sed -n 's|.*/\\([0-9a-fA-F]\\{4\\}:[0-9a-fA-F:.]*\\)/nvme.*|\\1|p')${\n}
        #pcie_addr=$(echo "$pcie_path" | sed -n 's|.*/\([0-9a-fA-F]\{4\}:[0-9a-fA-F:.]*\)/nvme.*|\1|p')
        SerialLibrary.Write Data    printf "$pcie_addr\n"${\n}
        #Sleep    1
        ${pcie_id}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${pcie_id}
        @{lines}=    Split To Lines    ${pcie_id}
        ${pcie_id}=      Get From List    ${lines}    -2
        
        #Get nvme LinkState 
        #SerialLibrary.Write Data    lspci -s ${pcie_id} -vvv | grep LnkSta: | sed 's/^\s*//'${\n}
        SerialLibrary.Write Data    sudo lspci -s ${pcie_id} -vvv | grep LnkSta: | sed 's\/^\\s*\/\/'${\n}
        #Sleep    1
        ${lnk_info}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        @{lines}=    Split To Lines    ${lnk_info}
        ${lnk_info}=      Get From List    ${lines}    -2
        #${link_check}=    Run Keyword And Return Status    Should Contain    ${lnk_info}    Speed 8GT/s, Width x1
        #Check PCIe Link Speed and Width for 8GT/s and x1 for the IMX8M Plus
        IF    'Speed 8GT/s' in '''${lnk_info} ''' and 'Width x1' in '''${lnk_info} '''
            Log    PCIe Link Speed match
        ELSE
            Log    PCIe Link Speed may change please check !!!!    level=WARN    console=${DEBUG_LOG}
        END
        #Get nvme Devstat
        SerialLibrary.Write Data    sudo lspci -s ${pcie_id} -vvv | grep DevSta: | sed 's\/^\\s*\/\/'${\n}
        #Sleep    1
        ${devstat_info}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        @{lines}=    Split To Lines    ${devstat_info}
        ${devstat_info}=      Get From List    ${lines}    -2
        ${devstat_check}=    Run Keyword And Return Status    Should Not Contain    ${devstat_info}    CorrErr+ NonFatalErr+ FatalErr+ UnsupReq+ AuxPwr+ TransPend+
        IF    ${devstat_check} 
            Log    PCIe Link did not find any errors 
        ELSE
            Log    PCIe Link may happen errors please check !!!!    level=WARN    console=${DEBUG_LOG}
        END
        Log     Model: ${dev_info} ====> ${nvme_dev} \(${pcie_id}\)    console=${DEBUG_LOG}
        Log     ${lnk_info}    console=${DEBUG_LOG}
        Log     ${devstat_info}\n    console=${DEBUG_LOG}  
    END

    IF    ${NVME_INITIAL_DEVICE_COUNT} == 0
        Set Suite Variable    ${NVME_INITIAL_DEVICE_COUNT}    ${dev_count}
        Log     Initial device count recorded: ${NVME_INITIAL_DEVICE_COUNT}    console=${DEBUG_LOG}
    END
    # new added when no NVME device connected output warning message

    IF    ${dev_count} == 0 and ${NVME_INITIAL_DEVICE_COUNT} == 0
        Log    No NVME device connected. Please check !!    level=WARN    console=${DEBUG_LOG}
        
    ELSE IF    ${dev_count} != ${NVME_INITIAL_DEVICE_COUNT}
    
        Log    NVME Device Lost!! Device Count:${dev_count} not equal Initial device count :${NVME_INITIAL_DEVICE_COUNT}    console=${DEBUG_LOG}
        
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${NVME_FAILURE_COUNT}    ${current_fail}
        Log     --->NVME FAIL COUNT : ${NVME_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
        Fail    NVME Device Lost!! Please check
   
    ELSE 
        
        Log    Device Count: ${dev_count} = Initial device count : ${NVME_INITIAL_DEVICE_COUNT} , Matched!!    console=${DEBUG_LOG}
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${NVME_SUCCESS_COUNT}    ${current_success}
        Log     --->NVME PASS COUNT : ${NVME_SUCCESS_COUNT}    console=${DEBUG_LOG}
        Sleep    1
    END

LTE Detect
    ${current_success}=    Get Variable Value    ${LTE_SUCCESS_COUNT}    ${0}
    ${current_fail}=    Get Variable Value    ${LTE_FAILURE_COUNT}    ${0}
    Reset Input Buffer    
    Reset Output Buffer
    Sleep    1
    ${LTE_detect}=    Run Keyword And Return Status     Check 4G Modem
    ${sim_present}=    Run Keyword And Return Status    Check SIM Card 
    
    IF    ${LTE_detect} and ${sim_present}
        Log    \nLTE device is detected\n    console=${DEBUG_LOG}  
        ${current_success}=    Evaluate    ${current_success} + 1
        Set Test Variable     ${LTE_SUCCESS_COUNT}    ${current_success}
        Log     --->LTE PASS COUNT : ${LTE_SUCCESS_COUNT}    console=${DEBUG_LOG}
    ELSE
        Log     \nLTE is not detected    console=${DEBUG_LOG}
        ${current_fail}=    Evaluate    ${current_fail} + 1
        Set Test Variable     ${LTE_FAILURE_COUNT}    ${current_fail}
        Log      --->LTE FAIL COUNT : ${LTE_FAILURE_COUNT}    level=WARN    console=${DEBUG_LOG}
        Sleep    1
        SerialLibrary.Write Data    sudo dmesg -T${\n} 
        ${dmesg_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${dmesg_log}
        Fail    \nLTE is not detected\n 
    END
