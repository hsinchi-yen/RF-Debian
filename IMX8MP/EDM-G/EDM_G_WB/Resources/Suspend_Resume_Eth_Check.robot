*** Settings ***
Resource        ../Resources/Common_Params.robot


*** Variables ***
${SUSPEND_WORD}        Suspending console(s)
${WAKEUP_WORD}         PM: suspend exit
${PINGFAIL_WORD}       Network is unreachable
${IP_GATEWAY}          10.88.88.1
${PING_TIME}           3
#The Ethernet interface has been defined in Common_Params.robot
#${ETH_INF}             eth0
${MAX_RETRY}    2

*** Keywords ***
#Deprecated: Set Resume DUT from Console And Set DUT to Sleep
# Set Resume DUT from Console And Set DUT to Sleep
#    SerialLibrary.Write Data    sudo sh -c "echo enabled >/sys/class/tty/$(awk '{print $1}' </proc/consoles)/power/wakeup"${\n}
#    #SerialLibrary.Write Data   echo enabled >/sys/class/tty/$(awk '{print $1}' </proc/consoles)/power/wakeup${\n}
#    Sleep    1
#    SerialLibrary.Write Data    sudo sh -c 'echo mem >/sys/power/state'${\n}
#    #SerialLibrary.Write Data   echo mem >/sys/power/state${\n}
#    Sleep    2
#    ${suspend_msg}=    SerialLibrary.Read All Data    UTF-8
#    #${suspend_msg}=    SerialLibrary.Read Until    ${SUSPEND_WORD}
#    #${suspend_msg}=    SerialLibrary.Read Until    ${TERMINATOR}
#    ${IsSuspend}=    Run Keyword And Return Status    Should Contain    ${suspend_msg}    ${SUSPEND_WORD}
#    ${IsNotBusy}=    Run Keyword And Return Status    Should Not Contain Any    ${suspend_msg}    I/O error     write error    resource busy
#    #Run Keyword And Continue On Failure    Should Not Contain    ${suspend_msg}    I/O error
#    Log    ${suspend_msg}

#    IF  ${IsNotBusy} == ${False} 
#        Log    Device or resource busy, try suspend again after 20 seconds        console=${DEBUG_LOG}
#        ${retry}=    Evaluate    ${retry} + 1
#         IF    ${retry} < ${MAX_RETRY}
#             Sleep    20
#             Set Resume DUT from Console And Set DUT to Sleep    ${retry}
#         ELSE
#             Log    Suspend failed after ${MAX_RETRY} attempts due to devices may busy   level=WARN     console=${DEBUG_LOG}
#         END
#    ELSE IF  ${IsSuspend} == ${True} and ${IsNotBusy} == ${True}  # Only suspend word appear but no errors
#        Log    System is suspending     console=${DEBUG_LOG}  
#    END
   
#    Sleep    10

Set Resume DUT from Console
    SerialLibrary.Write Data    sudo sh -c "echo enabled >/sys/class/tty/$(awk '{print $1}' </proc/consoles)/power/wakeup"${\n}
    ${set_dut_wakeup_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    message: ${set_dut_wakeup_log}    console=${DEBUG_LOG}
    Sleep    1

Get DUT MAC
    SerialLibrary.Write Data    ifconfig ${ETH_INF} | grep ether | awk -F ' ' '{print $2}'${\n}
    Sleep    1
    ${list_mac_log}=    SerialLibrary.Read All Data    UTF-8
    ${match_macid}=    Get Regexp Matches    ${list_mac_log}    \\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}
    ${return_macid}=    Convert To String    @{match_macid}
    Log    ${return_macid} 
    RETURN     ${return_macid} 

#Deprecated: Set Wake On Lan and Set DUT to Sleep
# Set Wake On Lan and Set DUT to Sleep
#     SerialLibrary.Write Data    sudo ethtool -s ${ETH_INF} wol g${\n}
#     Sleep    0.5
#     SerialLibrary.Write Data    sudo sh -c 'echo mem >/sys/power/state'${\n}
#     Sleep    2
#     ${suspend_msg}=    SerialLibrary.Read All Data    UTF-8
#     Run Keyword And Continue On Failure    Should Contain    ${suspend_msg}    ${SUSPEND_WORD}
#     Run Keyword And Continue On Failure    Should Not Contain    ${suspend_msg}    write error: Device or resource busy
#     Log    ${suspend_msg}
    
#     Sleep    10

Set Wake On Lan 
    SerialLibrary.Write Data    sudo ethtool -s ${ETH_INF} wol g${\n}
    ${set_wol_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    message: ${set_wol_msg}    console=${DEBUG_LOG}
    Sleep    0.5

Wake Up DUT from Sleep
    #send wake key \n
    SerialLibrary.Write Data    ${\n}${\n}
    #Sleep    0.2
    #SerialLibrary.Write Data    ${\n}
    #Sleep    1
    #${wakenup_msg}=    SerialLibrary.Read All Data    UTF-8
    ${wakenup_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Run Keyword And Continue On Failure    Should Contain    ${wakenup_msg}    ${WAKEUP_WORD}
    #Run Keyword And Continue On Failure    Should Not Contain    ${wakenup_msg}    write error: Device or resource busy
    Log    ${wakenup_msg}

Wake Up DUT via Ethernet Magic Packet
    #send magic Packet
    [Arguments]    ${dut_mac}
    Send Magic Packet    ${CONSOLE_ETH_INF}    ${dut_mac}
    Sleep    3
    #${wakenup_msg}=    SerialLibrary.Read All Data    UTF-8
    ${wakenup_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Run Keyword And Continue On Failure    Should Contain    ${wakenup_msg}    ${WAKEUP_WORD}
    #Run Keyword And Continue On Failure    Should Not Contain    ${wakenup_msg}    write error: Device or resource busy
    Log    ${wakenup_msg}

Eth Down Workaround
    #Solve the know issue after wake on lan 
    # Use nmcli command to instead of ifconfig command   
    SerialLibrary.Write Data    sudo nmcli device down ${ETH_INF}${\n}
    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Sleep    1
    # Use nmcli command to instead of ifconfig command
    SerialLibrary.Write Data    sudo nmcli device up ${ETH_INF}${\n}
    #Sleep    3
    ${workaround_record}=    Seriallibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${workaround_record}

Ethernet Interface Check
    SerialLibrary.Write Data    ping -I ${ETH_INF} ${IP_GATEWAY} -c ${PING_TIME} ${\n}
    ${ping_msg}=    SerialLibrary.Read Until    ${TERMINATOR}
    Run Keyword And Continue On Failure    Should Not Contain    ${ping_msg}    ${PINGFAIL_WORD}
    Log    ${ping_msg}

Wifi Interface Check
    SerialLibrary.Write Data    ping -I ${WIFI_INF} ${IP_GATEWAY} -c ${PING_TIME} ${\n}
    ${ping_msg}=    SerialLibrary.Read Until    ${TERMINATOR}
    Run Keyword And Continue On Failure    Should Not Contain    ${ping_msg}    ${PINGFAIL_WORD}
    Log    ${ping_msg}

Set DUT to Suspend handle
     [Arguments]    ${retry}=0
    SerialLibrary.Write Data    sudo sh -c 'echo mem >/sys/power/state'${\n}
    #SerialLibrary.Write Data   echo mem >/sys/power/state${\n}
    Sleep    2
    ${suspend_msg}=    SerialLibrary.Read All Data    UTF-8
    #${suspend_msg}=    SerialLibrary.Read Until    ${SUSPEND_WORD}
    #${suspend_msg}=    SerialLibrary.Read Until    ${TERMINATOR}
    ${IsSuspend}=    Run Keyword And Return Status    Should Contain    ${suspend_msg}    ${SUSPEND_WORD}
    ${IsNotBusy}=    Run Keyword And Return Status    Should Not Contain Any    ${suspend_msg}    I/O error     write error    resource busy
    #Run Keyword And Continue On Failure    Should Not Contain    ${suspend_msg}    I/O error
    Log    ${suspend_msg}
    
    IF  ${IsNotBusy} == ${False} 
        Log    Device or resource busy, try suspend again after 20 seconds        console=${DEBUG_LOG}
        ${retry}=    Evaluate    ${retry} + 1
            IF    ${retry} < ${MAX_RETRY}
                Sleep    20
                Set Resume DUT from Console And Set DUT to Sleep    ${retry}
            ELSE
                Log    Suspend failed after ${MAX_RETRY} attempts due to devices may busy   level=WARN     console=${DEBUG_LOG}
            END
    ELSE IF  ${IsSuspend} == ${True} and ${IsNotBusy} == ${True}  # Only suspend word appear but no errors
        Log    System is suspending     console=${DEBUG_LOG}  
    END