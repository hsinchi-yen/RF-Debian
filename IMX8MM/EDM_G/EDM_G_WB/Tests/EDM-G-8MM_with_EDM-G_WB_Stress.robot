*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_G_8MM _ EDM_G_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM-G-8MM_with_EDM-G_WB_Stress.robot
 Author            : lancey 
 Date created      : 20240218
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
...    AND     Bracketed Paste Mode Check
#...    AND    Initial Network Settings    ${TEST TAGS}
...    AND    Change Console Log Level

Test Teardown    Run Keywords    Close Serial Port       
...    AND    SSH Close All Connections 

*** Variables ***
#${SERIAL_PORT}      /dev/ttyS0
#${TERMINATOR}       root@edm-g-imx8mp:~#

*** Keywords ***
##

*** Test Cases ***  
Case TNPT-329
    [Tags]              stress    Memory
    [Documentation]     Memory stress Test - stressapptest 
    Stressapptest Test    43200
Case TNPT-344
    #Refer to IO_operation_on_multi_core_Stress_NG.robot
    [Tags]              robot:skip     stress    CPU
    [Documentation]     StressNG for 12hrs 
    StressNG Test    43200 

Case TNPT-330
    #Refer to GPU_Test.robot
    [Tags]              robot:skip     stress    GPU
    [Documentation]     GPU Test Glmark2 for 12hrs 
    GLMark2 Test    60

Case TNPT-196
    [Tags]              robot:skip     stress    Ethernet
    [Documentation]     LAN Interface up / down stress test 
    LAN Interface UP DOWN 500 times    10
Case TNPT-348
    [Tags]             robot:skip     stress    USB
    [Documentation]     USB device detect stress test 
    Power ON_OFF And USB detection Test    10

Case TNPT-331 
    [Tags]              stress    Wireless  
    [Documentation]     WIFI Stress 12H
    Start WIFI stress    43200

Case TNPT-167 
    [Tags]              robot:skip     stress    System
    [Documentation]     CPU_MEM_GPU_WIFI_Stresss
    Start CPU MEM GPU WIFI stress    60

Case TNPT-426
    [Tags]              stress    System
    [Documentation]     Full_Device_Power_ON_OFF_Test 
    Full device ON OFF     10
Case TNPT-427
    [Tags]              stress    System
    [Documentation]     SW reboot stress with full device test 
    Full device reboot    10
Case TNPT-419
    [Tags]              stress    System
    [Documentation]     Full_device Suspend Wake Up Test 
    Full device Suspend Wake Up Test     10  
