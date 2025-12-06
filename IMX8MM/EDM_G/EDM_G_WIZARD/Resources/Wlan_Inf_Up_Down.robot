*** Settings ***
Resource          ../Resources/Common_Params.robot

*** Variables ***
${WLAN_UP EVENT}        link becomes ready

*** Keywords ***
WIFI Init State Check
    SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF}${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_if_log}

WIFI Interface Down Test
    #SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF} down${\n}
    SerialLibrary.Write Data     sudo nmcli radio wifi off${\n}
    Sleep    5
    #SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF}${\n}
    SerialLibrary.Write Data     sudo ifconfig ${WIFI_INF}${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    Run Keyword And Continue On Failure    Should Not Contain    ${wifi_if_log}    inet
    Log    ${wifi_if_log}

WIFI Interface Up Test
    #SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF} up${\n}
    SerialLibrary.Write Data     sudo nmcli radio wifi on${\n}
    Sleep    5
    SerialLibrary.Write Data    sudo nmcli device wifi rescan${\n}
    Sleep    15
    SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF}${\n}
    Sleep    1
    ${wifi_if_log}=    SerialLibrary.Read All Data    UTF-8
    #Run Keyword And Continue On Failure    Should Contain    ${wifi_if_log}    ${WLAN_UP EVENT} 
    Run Keyword And Continue On Failure    Should Contain    ${wifi_if_log}    inet
    Log    ${wifi_if_log}