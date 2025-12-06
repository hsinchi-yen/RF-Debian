*** Comments ***
=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT-127
 Category          : Benchmark Test  
 Script name       : CPU Benchmark.robot
 Author            : Raymond 
 Date created      : 20250108
=========================================================================
Revised 20250224    Lance
Adjust script for remove redunt if else statement
Revised 20250618    Lance
Add Keywords for install sysbench utility via apt-get
-------------------------------------------------------------------------

*** Settings ***
Library        Collections
Library        DateTime
Library        Process
Resource       ../Resources/Common_Params.robot

*** Variables ***
#most of variables are defined in Common_Params.robot
     

*** Keywords ***
Run CPU benchmark Command 
    SW Package Check    sysbench 
    SerialLibrary.Write Data     grep processor /proc/cpuinfo | wc -l${\n}
    Sleep    1
    ${data}=    SerialLibrary.Read All Data    UTF-8
    @{lines}=    Split To Lines    ${data}
    ${CPU_Num}=      Get From List    ${lines}    1
    #Log    ${CPU_Num}
    Log    \nCPU Core Number is ${CPU_Num}    console=${DEBUG_LOG}
    SerialLibrary.Write Data    sysbench cpu --cpu-max-prime=100000 --threads=${CPU_Num} run${\n}   
    ${line}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}  
    Log    CPU Benchmark Result: ${line}    console=${DEBUG_LOG} 
    #to do add benchmark score verification
    RETURN    ${line}

# Install Sysbench Utility
#     [Documentation]    Install sysbench utility via apt-get
#     #check if sysbench is already installed
#     SerialLibrary.Write Data    dpkg -l | grep sysbench${\n}    
#     ${sysbench_installed_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
#     Log    ${sysbench_installed_log} console=${DEBUG_LOG}
#     #if sysbench is not installed, install it
#     ${is_sysbench_installed}=    Run Keyword And Return Status    Should Contain    ${sysbench_installed_log}    sysbench
#     IF    ${is_sysbench_installed} == False
#         Log    Sysbench is not installed, installing now...    console=${DEBUG_LOG}
#         #install sysbench
#         SerialLibrary.Write Data    sudo apt-get install sysbench -y${\n}
#         SerialLibrary.Read Until    ${Debian_TERMINATOR}
#         Sleep    2
#     ELSE
#         Log    Sysbench is already installed.    console=${DEBUG_LOG}
#     END


 
