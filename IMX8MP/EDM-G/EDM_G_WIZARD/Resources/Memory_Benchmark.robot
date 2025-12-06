*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNPT-128
 Category          : Benchmark Test  
 Script name       : Memory Benchmark.robot
 Author            : Raymond 
 Date created      : 20241112
=========================================================================
*** Settings ***
Library        Collections
Library        DateTime
Library        Process
Resource       ../Resources/Common_Params.robot

*** Variables ***
${test_loop}    1
#mem score spec.
${SCORE_SPEC}    5000

#ramspeed utility download link for debian
#ramspeed utility is a memory benchmark tool that measures the performance of memory subsystems.

${RAMSPEED_DOWNLOAD_LINK}        https://github.com/cruvolo/ramspeed-smp.git


*** Keywords ***
Run memory benchmark Command
    Check Ramspeed Installation
    SerialLibrary.Write Data    ramsmp -b 3 -l ${test_loop}${\n}
    ${mem_bench_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${mem_bench_log}
    Mem Score Verification    ${mem_bench_log}
  
#Read SerialConsole and output
#    WHILE    True
#        ${line}=    SerialLibrary.Read Until    ${\n}
#        Log     ${line}    console=yes
#        IF    '${TERMINATOR}' in '''${line}'''    BREAK
#    END

Mem Score Verification
    [Arguments]    ${test_score_log}
    @{lines}=    Split To Lines    ${test_score_log}
    ${avg_line}=      Get From List    ${lines}    -3
    Log    ${avg_line}

    ${last_avg_score}=       Get Regexp Matches    ${avg_line}        \\d+.\\d+
    ${last avg_score}=       Convert To String    ${last avg_score}[0]
    ${last avg_score}=       Convert To Number    ${last_avg_score}
    Log    ${last avg_score}    console=yes
    Should Be True        ${last_avg_score} > ${SCORE_SPEC}


#handling the ramspeed utility installation
Check Ramspeed Installation
    [Documentation]    Check if the ramspeed utility is installed
    SerialLibrary.Write Data    sudo find / | grep ramsmp | wc -l${\n}
    #Sleep    3    
    ${ramspeed_check_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}

    #fetch the number of ramsmp files
    ${ramsmp_count}=    Get Regexp Matches    ${ramspeed_check_log}    (?m)^\\s*(\\d+)\\s*
    ${ramsmp_count}=    Convert To Integer    ${ramsmp_count}[0]    


    Log    ${ramspeed_check_log}    console=${DEBUG_LOG}
    #${ramspeed_installed}=    Run Keyword And Return Status   Should Not Contain    ${ramspeed_check_log}    "ramsmp"
    IF    ${ramsmp_count} == 0
        Log    Ramspeed utility is not installed, installing now...    console=${DEBUG_LOG}
        SerialLibrary.Write Data    sudo apt install -y git${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    git clone ${RAMSPEED_DOWNLOAD_LINK}${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    cd ramspeed-smp && bash build.sh amd64${\n}
        Sleep    0.5
        SerialLibrary.Write Data    ${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    sudo cp ramsmp /usr/bin/${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    cd ~/${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    Ramspeed utility installation completed.    console=${DEBUG_LOG}
    ELSE
        Log    Ramspeed utility is already installed.    console=${DEBUG_LOG}
        #SerialLibrary.Write Data    cd ramspeed-smp${\n}
    END