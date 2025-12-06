*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_IMX93 _ EDM_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM-IMX93_with_EDM_WB_Stress.robot
 Author            : Raymond
 Date created      : 20250418
=========================================================================
*** Settings ***
Library           Collections
Library           String
Library           Process

#include resource
Resource          ../Resources/Common_Params.robot

Suite Setup       Run Keywords     Initial SERIAL PORT SET 
# ...    AND     SSH Open Connection And Log In  

# Suite Teardown    Run Keywords    Close Serial Port       AND     
# ...    SSH Close All Connections 


Test Setup       Run Keywords     Open Serial Port    
...    AND    SSH Open Connection And Log In    
...    AND    Initial Network Settings    ${TEST TAGS}
...    AND    Change Console Log Level

Test Teardown    Run Keywords    Close Serial Port       
...    AND    SSH Close All Connections 

*** Variables ***
#${SERIAL_PORT}      /dev/ttyS0
#${TERMINATOR}       root@edm-g-imx8mp:~#

*** Keywords ***
##

*** Test Cases ***  
Case TNUT-172
    [Tags]              robot:skip     stress    Memory
    [Documentation]     Memory stress Test - stressapptest 
    Git Clone stressapptest and Test
    Stressapptest Test    43200
Case TNUT-222
    #Refer to IO_operation_on_multi_core_Stress_NG.robot
    [Tags]              stress    CPU
    [Documentation]     StressNG for 12hrs 
    StressNG Test    43200 

Case TNUT-176
    #Refer to GPU_Test.robot
    [Tags]              robot:skip     stress    GPU
    [Documentation]     GPU Test Glmark2 for 12hrs 
    GLMark2 Test    43200

Case TNUT-196
    [Tags]              robot:skip     stress    Ethernet
    [Documentation]     LAN Interface up / down stress test 
    LAN Interface UP DOWN 500 times    
Case TNUT-204
    [Tags]             robot:skip     stress    USB
    [Documentation]     USB device detect stress test 
    Power ON_OFF And USB detection Test    10

Case TNUT-177 
    [Tags]              stress    Wireless  
    [Documentation]     WIFI Stress 12H
    Start WIFI stress    43200

Case TNUT-167 
    [Tags]              robot:skip     stress    System
    [Documentation]     CPU_MEM_GPU_WIFI_Stresss
    Start CPU MEM GPU WIFI stress    43200

Case TNUT-215
    [Tags]              robot:skip     stress    System
    [Documentation]     Full_Device_Power_ON_OFF_Test 
    Full device ON OFF     1
Case TNUT-208
    [Tags]              robot:skip     stress    System
    [Documentation]     SW reboot stress with full device test 
    Full device reboot    20
Case TNUT-216
    [Tags]              robot:skip     stress    System
    [Documentation]     Full_device Suspend Wake Up Test 
    Full device Suspend Wake Up Test     10
