=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : 870 - 874 power consumption test cases
 Category          : External Device - Power supply Operation  
 Script name       : Pwr_Consumption_Meas.robot
 Author            : Lance
 Date created      : 20250320
=========================================================================

*** Settings ***
Library           String
Library           Collections
Resource          ../Resources/Common_Params.robot


*** Variables ***
#Most variable are referred from Common_Params.robot
${PARSE_CPU_RATE}    top -bn1 | grep "Cpu(s)"
${GPU_BURN_CMD}      glmark2-es2-wayland --fullscreen --annotate
${POWER_DATA_FILE}        power_consumption_data_rows.dat
${POWER_REPORT_FILE}      power_consumption_report.html
*** Keywords *** 
Append Power Data Row
    [Arguments]    ${mode}    ${value}
    ${row}=    Catenate    <td style="width:80px;"><b>${mode}</b></td><td><pre>${value}</pre></td>
    Append To File    ${POWER_DATA_FILE}    <tr>${row}</tr>\n    encoding=UTF-8
Power Consumption with Idle Mode
    #Get the cpu usage rate
    Repeat Keyword    3    Read CPU Rate
    ${idle_pwr}=    Get Average Power Reading
    Log    Idle power consumption: ${idle_pwr} Watt    console=${DEBUG_LOG}
    Append Power Data Row    Idle     ${idle_pwr}
 
Power Consumption with Suspend Mode
    Set Resume DUT from Console And Set DUT to Sleep
    ${Suspend_pwr}=    Get Average Power Reading
    Log    Suspend power consumption: ${Suspend_pwr} Watt    console=${DEBUG_LOG}
    Wake Up DUT from Sleep
    Append Power Data Row    Suspend     ${suspend_pwr}
 
Power Consumption with GPU running
    #burn the gpu
    SerialLibrary.Write Data    ${GPU_BURN_CMD}${\n}
    Sleep    5
    ${gpu_burn_pwr}=    Get Average Power Reading
    Log    Burn GPU power consumption: ${gpu_burn_pwr} Watt    console=${DEBUG_LOG}
    #force the gpu test to be terminated
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    2
    ${gpu_end_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${gpu_burn_pwr}
    Append Power Data Row    GPU Running     ${gpu_burn_pwr}
  
Power Consumption with CPU Load
    SerialLibrary.Write Data     grep processor /proc/cpuinfo | wc -l${\n}
    Sleep    1
    ${data}=    SerialLibrary.Read All Data    UTF-8
    @{lines}=    Split To Lines    ${data}
    ${CPU_Num}=      Get From List    ${lines}    1
    SerialLibrary.Write Data    stress-ng -c ${CPU_Num}${\n}
    Sleep    20
    ${cpu_burn_pwr}=    Get Average Power Reading
    Log    Burn CPU power consumption: ${cpu_burn_pwr} Watt    console=${DEBUG_LOG}
    #force the cpu test to be terminated
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    2
    ${cpu_burn_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${cpu_burn_log}
    Append Power Data Row    CPU Running    ${cpu_burn_pwr}
   
Read CPU Rate
    SerialLibrary.Write Data    ${PARSE_CPU_RATE}${\n}
    Sleep    1
    ${cpu_rate_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${cpu_rate_log}
    ${gpu_burn_pwr}=    Get Average Power Reading


Generate Power Report HTML
    ${file_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${POWER_DATA_FILE}
    IF    ${file_exists} == ${False}
        Log    No power data available. Skipping report.
    END
    ${rows}=    Create List

    ${content}=    OperatingSystem.Get File    ${POWER_DATA_FILE}    encoding=UTF-8
    @{lines}=     Split To Lines    ${content}
    FOR    ${line}    IN    @{lines}
        IF    $line != ''
            Append To List    ${rows}    ${line}
        END
    END

    ${unique_rows}=    Remove Duplicates    ${rows}
    ${table}=    Create List
    Append To List    ${table}    <table border="1" style="border-collapse:collapse;text-align:left;">
    Append To List    ${table}    <tr><th style="width:80px;">Mode</th><th style="width:200px;">Power Consumption (Watt)</th></tr>
    FOR    ${row}    IN    @{unique_rows}
        Append To List    ${table}    ${row}
    END
    Append To List    ${table}    </table>
    ${html}=    Catenate    SEPARATOR=\n    @{table}
    Create File    ${POWER_REPORT_FILE}    ${html}    encoding=UTF-8
    Log    Power consumption report saved: ${POWER_REPORT_FILE}
    Log    ${html}    html=True