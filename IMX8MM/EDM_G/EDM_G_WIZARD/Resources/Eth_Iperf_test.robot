*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot
Library        ../Libraries/EnvVariablesReturnLib.py

*** Variables ***
${P_STREAMS}         4
${TEST_SECONDS}      10
# unit - Mbits/sec
${1G_RATE_SPEC}      820
${100M_RATE_SPEC}    90
${10M_RATE_SPEC}     8

${CRITERION_UNIT}    Mbits/sec

*** Keywords ***
ETH Iperf3 Tx Test
    Wifi Ip Address Checker
    ${eth_ip}=    Get Eth Ip Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${eth_ip} -P ${P_STREAMS} -t ${TEST_SECONDS}${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    Transmission Bitrate Check     ${Iperf3_log}    ${1G_RATE_SPEC}
    Wifi Ip Address Resume

ETH Iperf3 Rx Test
    Wifi Ip Address Checker
    ${eth_ip}=    Get Eth Ip Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${eth_ip} -P ${P_STREAMS} -t ${TEST_SECONDS} -R${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    Transmission Bitrate Check     ${Iperf3_log}    ${1G_RATE_SPEC}
    Wifi Ip Address Resume

ETH Iperf3 Bidirection Test
    Wifi Ip Address Checker
    ${eth_ip}=    Get Eth Ip Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${eth_ip} -P ${P_STREAMS} -t ${TEST_SECONDS} --bidir${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    Bidir Transmission Bitrate Check     ${Iperf3_log}
    Wifi Ip Address Resume

ETH Iperf3 10Base Tx Test
    Wifi Ip Address Checker
    ${eth_ip}=    Get Eth Ip Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${eth_ip} -P ${P_STREAMS} -t ${TEST_SECONDS}${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    Transmission Bitrate Check     ${Iperf3_log}    ${10M_RATE_SPEC}
    Wifi Ip Address Resume

ETH Iperf3 100Base Tx Test
    Wifi Ip Address Checker
    ${eth_ip}=    Get Eth Ip Address
    SerialLibrary.Write Data    iperf3 -c ${IPERF_SERV} -B ${eth_ip} -P ${P_STREAMS} -t ${TEST_SECONDS}${\n}
    ${Iperf3_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${Iperf3_log}
    Transmission Bitrate Check     ${Iperf3_log}    ${100M_RATE_SPEC}
    Wifi Ip Address Resume

Get Eth Ip Address
    SerialLibrary.Write Data    ifconfig ${ETH_INF}${\n}
    Sleep    1
    ${eth_chk_log}=        SerialLibrary.Read All Data    UTF-8
    ${eth_ip_match}=       Get Regexp Matches    ${eth_chk_log}    inet 10\.\\d+\.\\d+\.\\d+
    ${eth_ip_string}=      Strip String    @{eth_ip_match}    characters=inet${SPACE}
    Set Global Variable    ${eth_ip_string}
    RETURN   ${eth_ip_string}

Wifi Ip Address Checker
    #SerialLibrary.Write Data    connmanctl disable wifi${\n}
    #Use the nmcli command to disable wifi
    SerialLibrary.Write Data    sudo nmcli radio wifi off${\n}
    Sleep    0.5
    #Use the nmcli command to enable ethernet
    #SerialLibrary.Write Data    connmanctl enable ethernet${\n}
    SerialLibrary.Write Data    sudo nmcli connection up ${ETH_INF}${\n}
    Sleep    5
    ${wifi_chk_log}=        SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_chk_log}

Wifi Ip Address Resume
    #Use nmcli command to enable wifi
    #SerialLibrary.Write Data    connmanctl enable wifi${\n}
    SerialLibrary.Write Data    sudo nmcli radio wifi on${\n}

    Sleep    10
    ${wifi_chk_log}=        SerialLibrary.Read All Data    UTF-8
    Log    ${wifi_chk_log}

Transmission Bitrate Check
    [Arguments]    ${iperf_output}    ${rate_test_spec}    
    @{lines}=    Split To Lines    ${iperf_output}
    ${sender_line}=      Get From List    ${lines}    -5
    ${receiver_line}=    Get From List    ${lines}    -4

    Log    sender_content:$${sender_line}
    Log    receiver_content:${receiver_line}

    ${sender_rate}=        Get Regexp Matches    ${sender_line}           \\d+[.\\d+]*\\s${CRITERION_UNIT}
    ${receiver_rate}=      Get Regexp Matches    ${receiver_line}         \\d+[.\\d+]*\\s${CRITERION_UNIT}
    
    ${sender_rate}=        Convert To String     ${sender_rate}
    ${receiver_rate}=      Convert To String     ${receiver_rate}

    ${sender_digi}=        Get Regexp Matches     ${sender_rate}          \\d+[.\\d+]*
    ${receiver_digi}=      Get Regexp Matches     ${receiver_rate}        \\d+[.\\d+]*

    #${sender_digi}=        Convert To Integer    @{sender_digi}
    #${receiver_digi}=      Convert To Integer    @{receiver_digi}
    ${sender_digi}=        Convert To Number    @{sender_digi}
    ${receiver_digi}=      Convert To Number     @{receiver_digi}

    Log    sender_digi:${sender_digi} ${CRITERION_UNIT} 
    Log    receiver_digi:${receiver_digi} ${CRITERION_UNIT} 

    #Should Be True        ${sender_digi} > ${1G_RATE_SPEC}
    #Should Be True        ${receiver_digi} > ${1G_RATE_SPEC}

    Should Be True        ${sender_digi} > ${rate_test_spec} 
    Should Be True        ${receiver_digi} > ${rate_test_spec} 

Bidir Transmission Bitrate Check 
    [Arguments]    ${iperf_output}    
    @{lines}=    Split To Lines    ${iperf_output}
    ${tx_sender_line}=      Get From List    ${lines}    -15
    ${tx_receiver_line}=    Get From List    ${lines}    -14

    ${rx_sender_line}=      Get From List    ${lines}    -5
    ${rx_receiver_line}=    Get From List    ${lines}    -4

    Log    tx_sender_content:$${rx_sender_line}
    Log    tx_receiver_content:${rx_receiver_line}
    Log    rx_sender_content:$${rx_sender_line}
    Log    rx_receiver_content:${rx_receiver_line}

    ${tx_sender_rate}=        Get Regexp Matches    ${tx_sender_line}           \\d+[.\\d+]*\\s${CRITERION_UNIT}
    ${tx_receiver_rate}=      Get Regexp Matches    ${tx_receiver_line}         \\d+[.\\d+]*\\s${CRITERION_UNIT}
    ${rx_sender_rate}=        Get Regexp Matches    ${rx_sender_line}           \\d+[.\\d+]*\\s${CRITERION_UNIT}
    ${rx_receiver_rate}=      Get Regexp Matches    ${rx_receiver_line}         \\d+[.\\d+]*\\s${CRITERION_UNIT}
    
    ${tx_sender_rate}=        Convert To String     ${tx_sender_rate}
    ${tx_receiver_rate}=      Convert To String     ${tx_receiver_rate}
    ${rx_sender_rate}=        Convert To String     ${rx_sender_rate}
    ${rx_receiver_rate}=      Convert To String     ${rx_receiver_rate}

    ${tx_sender_digi}=        Get Regexp Matches     ${tx_sender_rate}          \\d+[.\\d+]*
    ${tx_receiver_digi}=      Get Regexp Matches     ${tx_receiver_rate}        \\d+[.\\d+]*
    ${rx_sender_digi}=        Get Regexp Matches     ${rx_sender_rate}          \\d+[.\\d+]*
    ${rx_receiver_digi}=      Get Regexp Matches     ${rx_receiver_rate}        \\d+[.\\d+]*


    ${tx_sender_digi}=        Convert To Number     @{tx_sender_digi}
    ${tx_receiver_digi}=      Convert To Number     @{tx_receiver_digi}
    ${rx_sender_digi}=        Convert To Number     @{rx_sender_digi}
    ${rx_receiver_digi}=      Convert To Number     @{rx_receiver_digi}

    Log    tx_sender_digi:${tx_sender_digi} ${CRITERION_UNIT} 
    Log    tx_receiver_digi:${tx_receiver_digi} ${CRITERION_UNIT} 
    Log    rx_sender_digi:${rx_sender_digi} ${CRITERION_UNIT} 
    Log    rx_receiver_digi:${rx_receiver_digi} ${CRITERION_UNIT} 

    Should Be True        ${tx_sender_digi} > ${1G_RATE_SPEC}
    Should Be True        ${tx_receiver_digi} > ${1G_RATE_SPEC}
    Should Be True        ${rx_sender_digi} > ${1G_RATE_SPEC}
    Should Be True        ${rx_receiver_digi} > ${1G_RATE_SPEC}




