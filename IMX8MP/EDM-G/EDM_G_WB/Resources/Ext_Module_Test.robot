=========================================================================
 Copyright 2026 Technexion Ltd.
 Test Case No      : TNUT-431
 Category          : M.2 WiFi Device Functionality 
 Script name       : Ext_Module_Test.robot
 Author            : Lance
 Date created      : 2025-06-10
 System under test : Debian-based Linux System
=========================================================================
Test purpose and tweak test scenario to fit in debian system:
- To verify the M.2 WiFi device functionality
- To verify the WiFi connection stability
- To verify the WiFi data transfer speed
-------------------------------------------------------------------------

*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot

*** Variables ***
#most common variables are defined in Common_Params.robot
${M2_WIFI_DEV_NAME}    wlp1s0    # Adjust based on your system
${M2_WIFI_DEV_KEYWORD}    Qualcomm Atheros QCA9377
#${M2_BT_DEV_NAME}    hci0
${M2_BT_DEV_KEYWORD}    Qualcomm Atheros Communications 


*** Keywords ***
M.2 WiFi Device Detection
    [Documentation]    Verify M.2 WiFi device is detected and available
    SerialLibrary.Write Data    lspci | grep -i "${M2_WIFI_DEV_KEYWORD}"${\n}
    Sleep    1
    ${lspci_log}=    SerialLibrary.Read All Data    UTF-8
    Should Contain    ${lspci_log}    "${M2_WIFI_DEV_KEYWORD}"
    Log    M.2 WiFi device detected: ${lspci_log}
    
    SerialLibrary.Write Data    ifconfig wlp1s0${\n}
    Sleep    1
    ${ifconfig_log}=    SerialLibrary.Read All Data    UTF-8
    Should Contain    ${ifconfig_log}    ${M2_WIFI_DEV_NAME}
    Log    WiFi interface ${M2_WIFI_DEV_NAME} detected: ${ifconfig_log}

M.2 WiFi Interface Up Test
    [Documentation]    Bring up M.2 WiFi interface
    SerialLibrary.Write Data    sudo nmcli device up ${M2_WIFI_DEV_NAME}${\n}
    Sleep    2
    ${wifi_up_log}=    SerialLibrary.Read All Data    UTF-8
    Log    WiFi interface up: ${wifi_up_log}

M.2 WiFi Interface Down Test
    [Documentation]    Bring down M.2 WiFi interface
    SerialLibrary.Write Data    sudo nmcli device down ${M2_WIFI_DEV_NAME}${\n}
    Sleep    2
    ${wifi_down_log}=    SerialLibrary.Read All Data    UTF-8
    Log    WiFi interface down: ${wifi_down_log}
    
M.2 WiFi Connection Test
    [Documentation]    Test M.2 WiFi connection to specified SSID
    [Arguments]    ${WIFI_SSID}=TECHNEXION-RDTEST-5G
    
    # Ensure interface is up
    M.2 WiFi Interface Up Test
    # Scan for networks
    SerialLibrary.Write Data    sudo nmcli device wifi list | grep "${WIFI_SSID}"${\n}
    Sleep    2
    ${wifi_scan_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_scan_log}    console=${DEBUG_LOG}


    # Connect to WiFi
    SerialLibrary.Write Data    sudo nmcli device wifi connect ${WIFI_SSID} password ${WIFI_PASSPHRASE} ifname ${M2_WIFI_DEV_NAME}${\n}
    ${wlan_conn_log}=    SerialLibrary.Read Until    successfully activated
    Sleep    2
     Log    ${wlan_conn_log}

    ${wifi_ok}=    Run Keyword And Return Status    Should Contain   ${wlan_conn_log}     ${WIFI_CONN_OK_MSG}

    # Verify connection
    SerialLibrary.Write Data    sudo nmcli device status | grep ${WIFI_SSID}${\n}
    Sleep    1
    ${wifi_conn_stat_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_conn_stat_log}    console=${DEBUG_LOG}
    Should Contain     ${wifi_conn_stat_log}   connected

    Reset Input Buffer
    Get M.2 WiFi IP Address
    Log    \nM.2 WiFi connected IP is : ${m2_wifi_ip_string}\n    console=${DEBUG_LOG}

Get M.2 WiFi IP Address
    [Documentation]    Get IP address of M.2 WiFi interface
    FOR    ${count}    IN RANGE     1    11    
        SerialLibrary.Write Data    ifconfig ${M2_WIFI_DEV_NAME}${\n}
        Sleep    3
        ${wifi_chk_log}=        SerialLibrary.Read All Data    UTF-8
        ${wifi_match_status}=    Run Keyword And Return Status    Should Match Regexp    ${wifi_chk_log}    inet 10.88.\\d+.\\d+
        IF    ${wifi_match_status} == ${True}
            Log    Connected: ${wifi_chk_log}
            Exit For Loop
        END
    END
    ${wifi_ip_match}=       Get Regexp Matches    ${wifi_chk_log}    inet 10\.88\.\\d+\.\\d+
    ${m2_wifi_ip_string}=      Strip String    @{wifi_ip_match}    characters=inet${SPACE}
    Set Global Variable    ${m2_wifi_ip_string}
    
    RETURN   ${m2_wifi_ip_string}

M.2 WiFi Iperf3 Tx Test
    [Documentation]    Test M.2 WiFi transmission performance
    Eth Ip Address Checker
    ${m2_wifi_ip}=    Get M.2 WiFi IP Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${m2_wifi_ip} -P ${P_STREAMS} -t ${TEST_SECONDS}${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    M.2 WiFi Transmission Bitrate Check    ${Iperf3_log}    ${TX_RATE_SPEC}
    Eth Ip Address Resume

M.2 WiFi Transmission Bitrate Check
    [Documentation]    Check M.2 WiFi transmission bitrate meets specification
    [Arguments]    ${iperf_output}   ${test_spec}
    @{lines}=    Split To Lines    ${iperf_output}
    ${sender_line}=      Get From List    ${lines}    -5
    ${receiver_line}=    Get From List    ${lines}    -4

    Log    sender_content:${sender_line}
    Log    receiver_content:${receiver_line}

    ${sender_rate}=        Get Regexp Matches    ${sender_line}           \\d+[.\\d+]*\\s${CRITERION_UNIT}
    ${receiver_rate}=      Get Regexp Matches    ${receiver_line}         \\d+[.\\d+]*\\s${CRITERION_UNIT}
    
    ${sender_rate}=        Convert To String     ${sender_rate}
    ${receiver_rate}=      Convert To String     ${receiver_rate}

    ${sender_digi}=        Get Regexp Matches     ${sender_rate}          \\d+[.\\d+]*
    ${receiver_digi}=      Get Regexp Matches     ${receiver_rate}        \\d+[.\\d+]*

    ${sender_digi}=        Convert To Number   @{sender_digi}
    ${receiver_digi}=      Convert To Number    @{receiver_digi}

    Log    sender_digi:${sender_digi} ${CRITERION_UNIT} 
    Log    receiver_digi:${receiver_digi} ${CRITERION_UNIT} 

    Should Be True        ${sender_digi} >= ${test_spec}
    Should Be True        ${receiver_digi} >= ${test_spec}


M.2 WiFi MAC Check
    [Documentation]    Get and verify M.2 WiFi MAC address
    SerialLibrary.Write Data    ifconfig ${M2_WIFI_DEV_NAME}${\n}
    Sleep    1
    ${wifiinf_log}=    SerialLibrary.Read All Data     UTF-8
    ${wifi_mac}=    Get Regexp Matches    ${wifiinf_log}    \\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}
    Log     M.2 WiFi MAC: ${wifi_mac}
    Should Not Be Empty    ${wifi_mac}
    RETURN    ${wifi_mac}

M.2 WiFi Connection Configuration Purge
    [Documentation]    Purge M.2 WiFi connection configuration
    [Arguments]    ${WIFI_SSID}=TECHNEXION-RDTEST-5G
    SerialLibrary.Write Data    sudo nmcli connection delete ${WIFI_SSID}${\n}
    Sleep    1
    ${purge_log}=    SerialLibrary.Read All Data    UTF-8
    Log    WiFi connection purge log: ${purge_log}
    Should Contain    ${purge_log}    deleted

M.2 BT Device Detection
    [Documentation]    Verify M.2 Bluetooth device is detected and available
    SerialLibrary.Write Data    lspci | grep -i "${M2_BT_DEV_KEYWORD}"${\n}
    Sleep    1
    ${lspci_log}=    SerialLibrary.Read All Data    UTF-8
    Should Contain    ${lspci_log}    ${M2_BT_DEV_KEYWORD}
    Log    M.2 Bluetooth device detected: ${lspci_log}

M.2 BT Device Up Test
    [Documentation]    Bring up M.2 Bluetooth device
    SerialLibrary.Write Data    sudo hciconfig ${M2_BT_DEV_NAME} up${\n}
    Sleep    2
    ${bt_up_log}=    SerialLibrary.Read All Data    UTF-8
    Log    Bluetooth device up: ${bt_up_log}

M.2 BT Device Down Test
    [Documentation]    Bring down M.2 Bluetooth device
    SerialLibrary.Write Data    sudo hciconfig ${M2_BT_DEV_NAME} down${\n}
    Sleep    2
    ${bt_down_log}=    SerialLibrary.Read All Data    UTF-8
    Log    Bluetooth device down: ${bt_down_log}

M.2 BT Device Scan Test
    [Documentation]    Scan for Bluetooth devices
    ${M2_BT_DEV_NAME}=    Find USB HCI Device
    SerialLibrary.Write Data    sudo hcitool -i ${M2_BT_DEV_NAME} scan${\n}
    ${bt_scan_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    Bluetooth scan results: ${bt_scan_log}
    
    # Check if the scan results contain the expected device
    ${usb_hci_scan_results}=    Run Keyword And Return Status    Should Match Regexp    ${bt_scan_log}    \\s+\\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}:\\w{2}\\s+.*    # Match valid Bluetooth device entries
    IF    ${usb_hci_scan_results}
        Log    Bluetooth scan completed successfully
    ELSE
        Fail    Bluetooth scan did not return expected results
    END

Find USB HCI Device
    [Documentation]    Find USB HCI device
    SerialLibrary.Write Data    hciconfig -a | grep -i "USB"${\n}
    Sleep    1
    ${lsusb_log}=    SerialLibrary.Read All Data    UTF-8
    ${usb_hci_match}=    Get Regexp Matches    ${lsusb_log}    hci\\d+
    ${usb_hci_identifier}=    Get From List    ${usb_hci_match}    0
    Log     ${usb_hci_identifier}
    RETURN    ${usb_hci_identifier}


