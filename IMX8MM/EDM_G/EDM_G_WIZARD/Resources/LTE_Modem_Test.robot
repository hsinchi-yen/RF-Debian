=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : TNPT-50/184  Cross-compatibility for M.2 USB 4G/5G Modem , TNPT-51 Micro-SIM / Nano SIM detection
 Category          : Functional Test  
 Script name       : LTE_Modem_Test.robot
 Author            : Lance
 Date created      : 20250603
=========================================================================
Initial date : 20250220 , current applicable for all M.2 PCIE interfaces
Revised date : 20250603 , fit 4G/5G LTE testing with modem manager on debian system
                -added unlock sim pin while in locked state 
                -added static ip setting for LN930   
=========================================================================

*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot
Library        ../Libraries/EnvVariablesReturnLib.py
Library        String


*** Variables ***
${WWW_TEST_SITE}             www.google.com
@{VERIFIED_MODEMS}=          Sierra Wireless    LN920    LN930     Quectel    Qualcomm    SDXPRAIRIE-MTP
${PING_CHECK_VERIFY_WORD}    5 received, 0% packet loss
${PIN_CODE}    0000
${MODEM_INF}     wwan0
*** Keywords *** 
Check 4G Modem
    SerialLibrary.Write Data    lsusb${\n}
    Sleep    1
    ${lsusb_log}=    SerialLibrary.Read All Data    UTF-8
    ${modem_up_status}=    Run Keyword And Return Status    Should Contain Any    ${lsusb_log}    @{verified_modems}
    ${LN930}=         Run Keyword And Return Status    Should Contain    ${lsusb_log}    LN930
    
    Log    ${lsusb_log}
    RETURN    ${modem_up_status}    ${LN930}

Check SIM Card 
    ${MID}=    Get Modem ID 
    #SerialLibrary.Write Data    /usr/lib/ofono/test/list-modems | grep -iE "\\[ org.ofono.SimManager \\]" -A 14${\n}
    SerialLibrary.Write Data    sudo mmcli -i ${MID} --sim=any${\n}
    Sleep    1
    ${simlog}=    SerialLibrary.Read All Data    UTF-8
    Log    ${simlog}    console=${DEBUG_LOG}
    Should Contain    ${simlog}    /org/freedesktop/ModemManager1/SIM
    Should Contain    ${simlog}    active: yes

# Disconnect Eth and wlan via connmanctl
#     SerialLibrary.Write Data    ifconfig ${ETH_INF} down${\n}
#     SerialLibrary.Write Data    ifconfig ${WIFI_INF} down${\n}
#     Sleep    1
#     SerialLibrary.Write Data    ifconfig -a | grep -iE "end\\w+:|wlan\\w:|ppp\\w:" -A 6${\n}
#     Sleep    2
#     ${infs_log}=    SerialLibrary.Read All Data    UTF-8
#     Log    ${infs_log}    console=True

# Reconnect Eth and wlan via connmanctl
#     SerialLibrary.Write Data    ifconfig ${ETH_INF} up${\n}
#     SerialLibrary.Write Data    ifconfig ${WIFI_INF} up${\n}
#     Sleep    1
#     SerialLibrary.Write Data    ifconfig -a | grep -iE "end\\w+:|wlan\\w:|ppp\\w:" -A 6${\n}
#     Sleep    2
#     ${infs_log}=    SerialLibrary.Read All Data    UTF-8
#     Log    ${infs_log}    console=True

Get Modem ID 
     SerialLibrary.Write Data    sudo mmcli -L | grep -o '/Modem/[0-9]'${\n}
     Sleep    1
     ${modem_line}=    Read All Data   UTF-8
     ${id_match}=    Get Regexp Matches    ${modem_line}    \/Modem\/([0-9])
     ${modem_line}=    Set Variable    ${id_match[0]}
     ${modem_id}=         Replace String    ${modem_line}    /Modem/    ${EMPTY}
     Log    Found Modem ID: ${modem_id}
     RETURN    ${modem_id}
Modem Ping Test
    SerialLibrary.Write Data    ifconfig ${MODEM_INF}${\n}
    #SerialLibrary.Write Data    ifconfig wwan0${\n}
    Sleep    1
    ${modem_up_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${modem_up_log}    console=${DEBUG_LOG}
    SerialLibrary.Write Data    ping -c 5 -I ${MODEM_INF} ${WWW_TEST_SITE}${\n}
    ${modem_ping_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${modem_ping_log}    console=${DEBUG_LOG}
    Run Keyword And Continue On Failure    Should Contain    ${modem_ping_log}    5 received, 0% packet loss
    


Check LTE state
    # Get modem ID for subsequent commands
    ${MID}=    Get Modem ID    

    # Check modem state via mmcli command
    SerialLibrary.Write Data    sudo mmcli -m ${MID} |grep state${\n}
    ${modem_output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR} 
    Log    ${modem_output}

    # Handle registered state - SIM is registered but not connected
    Run Keyword If    'state: registered' in $modem_output   
    ...    Run keywords     
    ...    Log    SIM Card in registered state     console=${DEBUG_LOG}
    ...    AND    Connect Modem
    
    # Handle already connected state
    Run Keyword If    'state: connected' in $modem_output    
    ...    Log    Modem connected already      console=${DEBUG_LOG}

    # Handle locked state - SIM needs PIN unlock
    Run Keyword If    'state: locked' in $modem_output    
    ...    Run keywords    
    ...    Log    SIM Pin in locked state    level=WARN    console=${DEBUG_LOG}
    ...    AND    Unlock SIM PIN
    ...    AND    Connect Modem
    ...    AND    Log    SIM PIN unlocked and modem connected    console=${DEBUG_LOG}

    # Handle failed state - get failure reason and fail test
    Run Keyword If    'failed' in $modem_output     
    ...    Run Keywords
    ...    Write And Wait For Prompt    sudo mmcli -m ${MID} | grep "failed reason"${\n}
    ...    AND    Fail    Checked Modem in failed state 
    # Handle enabled state - Modem is not yet registered
    Run Keyword If    'enabled' in $modem_output     
    ...    Run Keywords
    ...    Write And Wait For Prompt    sudo mmcli -m ${MID} | grep "signal quality"${\n}
    ...    AND    Fail    Modem is not yet to register to any internet,check antenna first



Get WWAN IP Address
    SerialLibrary.Write Data    ifconfig wwan0${\n}
    Sleep    1
    ${wwan_chk_log}=        SerialLibrary.Read All Data    UTF-8
    ${wwan_ip_match}=       Get Regexp Matches    ${wwan_chk_log}    inet 10\.\\d+\.\\d+\.\\d+
    ${wwan_ip_string}=      Strip String    @{wwan_ip_match}    characters=inet${SPACE}
    Set Global Variable    ${wwan_ip_string}
    RETURN   ${wwan_ip_string}

Write And Wait For Prompt
    [Timeout]      15s
    [Arguments]    ${cmd}    
    SerialLibrary.Write Data     ${cmd}${\n}
    ${response}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}     
    Log    ${response}
    RETURN   ${response}

Unlock SIM PIN
    ${MID}=    Get Modem ID 
    ${unlock_response}=    Write And Wait For Prompt    sudo mmcli -i ${MID} --pin=${PIN_CODE}
    Should Contain    ${unlock_response}    successfully sent PIN code to the SIM

Connect Modem   
    ${MID}=    Get Modem ID
    # do retries for some cases like LN930
    FOR    ${counter}    IN RANGE    1    3
        ${connect_response}=    Write And Wait For Prompt    sudo mmcli -m ${MID} --simple-connect="apn=internet"
        IF    'error' in $connect_response
            Log    error found then do a retry:${counter}
            Sleep    5
            CONTINUE
        ELSE
            Should Contain    ${connect_response}   successfully connected the modem  
        END
    END
    Log    ${connect_response} 


Set Static IP From Modem
    # Get modem ID and bearer information
    ${MID}=    Get Modem ID
    ${static_ip}=    Write And Wait For Prompt    sudo mmcli -bearer ${MID}

    # Extract IP address, prefix, gateway and DNS parameters from bearer info
    ${address}=    Get Regexp Matches    ${static_ip}     address:\\s*(\\d+\\.\\d+\\.\\d+\\.\\d+)
    ${prefix}=     Get Regexp Matches    ${static_ip}    prefix:\\s*(\\d+)
    ${gateway}=    Get Regexp Matches    ${static_ip}    gateway:\\s*(\\d+\\.\\d+\\.\\d+\\.\\d+)
    ${dns}=        Get Regexp Matches    ${static_ip}    dns:\\s*([\\d\\.]+(?:,\\s*[\\d\\.]+)*)

    # Clean up extracted address
    ${address_line}=         Set Variable    ${address[0]}
    ${ip_only}=         Replace String    ${address_line}    address:${SPACE}    ${EMPTY}

    # Convert prefix to netmask
    ${prefix_line}=    Set Variable    ${prefix[0]}
    ${prefix_only}=         Replace String    ${prefix_line}    prefix:${SPACE}    ${EMPTY}
    ${prefix_int}=     Convert To Integer    ${prefix_only}
    ${mask}=       Evaluate    "255.255.255.0" if ${prefix_int} == 24 else "255.255.0.0" if ${prefix_int} == 16 else "255.0.0.0"

    # Clean up gateway
    ${gw_line}=         Set Variable    ${gateway[0]}
    ${gw_only}=    Replace String    ${gw_line}    gateway:${SPACE}    ${EMPTY}

    # Split DNS servers into list, here not yet to deal with "dns: " string remove , but it works current 
    ${dns_list}=   Split String    ${dns[0]}    ,

    Log    Setting static IP: ${ip_only}/${prefix_only} gw ${gw_only} dns ${dns_list}

    # Configure network interface with static IP
    Write And Wait For Prompt    ifconfig ${MODEM_INF} ${ip_only} netmask ${mask} up
    Write And Wait For Prompt    route add default gw ${gw_only}
    # Configure DNS servers
    Write And Wait For Prompt    echo "" > /etc/resolv.conf    #empty configure first
  
    FOR    ${dns_item}    IN    @{dns_list}
        ${clean_item}=    Replace String    ${dns_item}    dns:    ${EMPTY}
        ${clean_item}=    Strip String    ${clean_item}
     
        Write And Wait For Prompt    echo "nameserver ${clean_item}" >> /etc/resolv.conf
       
    END
    Log    Static IP and DNS configured finished

LTE Modem test with ModemManager
    # Check if modem is present and identify if it's LN930
    ${modem_status}    ${LN930}=    Check 4G Modem
    
    IF    ${modem_status} == ${False}
        Fail    Modem is not available or attached to the board
    
    ELSE IF    ${LN930} == ${True}
        # LN930 modem requires static IP configuration
        Sleep    10    #wait for device ready 
        Get Modem ID 
        Check LTE state
        Set Static IP From Modem
        Get WWAN IP Address 
        Modem Ping Test
    ELSE 
       # For other modems, use DHCP to get IP configuration
       Get Modem ID 
       Check LTE state
       Write And Wait For Prompt     sudo timeout 15 udhcpc -i ${MODEM_INF}${\n}   
       Get WWAN IP Address    
       Modem Ping Test
       
    END