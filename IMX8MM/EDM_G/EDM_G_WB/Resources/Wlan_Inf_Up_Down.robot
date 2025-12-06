*** Settings ***
Resource          ../Resources/Common_Params.robot

*** Variables ***
${WLAN_UP EVENT}        link becomes ready

*** Keywords ***
WIFI Init State Check
    SerialLibrary.Write Data    ifconfig ${WIFI_INF}${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_if_log}

WIFI Interface Down Test
    SerialLibrary.Write Data    ifconfig ${WIFI_INF} down${\n}
    Sleep    10
    SerialLibrary.Write Data    ifconfig${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    Run Keyword And Continue On Failure    Should Not Contain    ${wifi_if_log}    ${WIFI_INF}: flags
    Log    ${wifi_if_log}

WIFI Interface Up Test
    SerialLibrary.Write Data    ifconfig ${WIFI_INF} up${\n}
    Sleep    3
    
    SerialLibrary.Write Data     ifconfig ${WIFI_INF}${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    #Run Keyword And Continue On Failure    Should Contain    ${wifi_if_log}    ${WLAN_UP EVENT} 
    Run Keyword And Continue On Failure    Should Contain    ${wifi_if_log}    inet
    Log    ${wifi_if_log}
    SerialLibrary.Write Data    sudo nmcli device wifi list | cat ${\n}
    Sleep    1
    ${wifi_scan_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log    ${wifi_scan_log}