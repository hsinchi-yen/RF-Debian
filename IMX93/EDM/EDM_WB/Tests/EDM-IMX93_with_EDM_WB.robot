*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_IMX93 _ EDM_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM-IMX93_with_EDM_WB.robot
 Author            : RaymondC
 Date created      : 202407/30
=========================================================================
*** Settings ***
Library           Collections
Library           String
Library           Process

#include resource
Resource          ../Resources/Common_Params.robot

Suite Setup       Run Keywords     Open Serial Port 
...    AND     SSH Open Connection And Log In  

Suite Teardown    Run Keywords    Close Serial Port       AND     
...    SSH Close All Connections 

*** Variables ***
#${SERIAL_PORT}      /dev/ttyS0
#${TERMINATOR}       root@edm-g-imx8mp:~#

*** Keywords ***
##

*** Test Cases ***
Case TNUT-6
    [Tags]              Test A-System and Function    
    [Documentation]     SOM and baseboard Information
    System Info Check
Case TNUT-11 
    [Tags]              Test A-System and Function    
    [Documentation]     Giga LAN1 - Ethernet Interface UP/DOWN
    LAN1 Interface DOWN Test
    LAN1 Interface UP Test
Case TNUT-371 
    [Tags]              Test A-System and Function    
    [Documentation]     Giga LAN2 - Ethernet Interface UP/DOWN
    LAN2 Interface DOWN Test
    LAN2 Interface UP Test
Case TNUT-153 
    [Tags]              Test A-System and Function
    [Documentation]     Watch Dog Timer
    Enable The Watchdog Via Devfs
    Trigger The Watchdog Via Test Commandline

Case TNUT-26
    [Tags]              Test A-System and Function    
    [Documentation]     UART console check
    Check Console State Dmesg
    Check Console ID in virtual filesystem directory

Case TNUT-158
    [Tags]              Test A-System and Function   
    [Documentation]     Software reboot
    Send Reboot command then Check Reboot State And Relogin

Case TNUT-8 and TNUT-160 
    [Tags]              Test A-System and Function     
    [Documentation]     Enter Uboot Mode and Uboot boot Test 
    Enter Uboot Mode then Check Uboot prompt and boot

Case TNUT-408
    [Tags]              Test A-System and Function   
    [Documentation]     GPIO-LED - LED5
    GPIO_LED_Test

Case TNUT-402
    [Tags]              Test A-System and Function   
    [Documentation]     Bluetooth - Interface UP/DOWN
    BT Init State Check
    BT Interface Down Test
    BT Interface Up Test

Case TNUT-444
    [Tags]              Test A-System and Function   
    [Documentation]     GPIO - PINS mapping correctness 
    Dump GPIO Port Mapping info
    
Case TNUT-10
    [Tags]              Test A-System and Function       
    [Documentation]     MAC ID check
    LAN1 Ethernet MAC Check
    LAN2 Ethernet MAC Check
    WIFI MAC Check
    BT MAC Check

Case TNUT-24    
    [Tags]              Test A-System and Function       ethcheckwake
    [Documentation]     Suspend/Resume and check ethernet function
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    #Sleep    3
    Sleep    10
    LAN1 Ethernet Interface Check
    Sleep    2
    LAN2 Ethernet Interface Check

Case TNUT-12    
    [Tags]              Test A-System and Function       ping
    [Documentation]     Giga LAN1 - DHCP, ICMP Ping (IPv4)
    LAN1 IPv4 Ping Test
Case TNUT-372    
    [Tags]              Test A-System and Function       ping
    [Documentation]     Giga LAN2 - DHCP, ICMP Ping (IPv4)
    LAN2 IPv4 Ping Test
Case TNUT-13    
    [Tags]              Test A-System and Function       
    [Documentation]     Giga LAN1 - DHCP, ICMP Ping (IPv6)
    LAN1 IPv6 Ping Test
Case TNUT-373    
    [Tags]              Test A-System and Function       
    [Documentation]     Giga LAN2 - DHCP, ICMP Ping (IPv6)
    LAN2 IPv6 Ping Test
Case TNUT-14 and TNUT-31
    [Tags]              Test A-System and Function      
    [Documentation]     Giga LAN1 - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    LAN1 Set 10Mb Test
    LAN1 Set 100Mb Test
    LAN1 Set 1000Mb Test
Case TNUT-374 and TNUT-380
    [Tags]              Test A-System and Function      
    [Documentation]     Giga LAN2 - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    LAN2 Set 10Mb Test
    LAN2 Set 100Mb Test
    LAN2 Set 1000Mb Test
Case TNUT-16
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN1 - TX Ethernet performance (upload)    
    LAN1 ETH Iperf3 Tx Test
Case TNUT-376
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN2 - TX Ethernet performance (upload)    
    LAN2 ETH Iperf3 Tx Test
Case TNUT-367
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN1 - RX Ethernet performance (Download)    
    LAN1 ETH Iperf3 Rx Test
Case TNUT-671
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN2 - RX Ethernet performance (Download)    
    LAN2 ETH Iperf3 Rx Test

Case TNUT-368
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN1 - TX/RX Ethernet performance (Bi-Direction)    
    LAN1 ETH Iperf3 Bidirection Test
Case TNUT-672
    [Tags]              Test A-System and Function     eth
    [Documentation]     Giga LAN2 - TX/RX Ethernet performance (Bi-Direction)    
    LAN2 ETH Iperf3 Bidirection Test
Case TNUT-18
    [Tags]              Test A-System and Function   wol
    [Documentation]     Giga LAN1 - Wake on LAN 
    ${dut_mac}=    LAN1 Get DUT MAC
    LAN1 Set Wake On Lan and Set DUT to Sleep
    LAN1 Wake Up DUT via Ethernet Magic Packet    ${dut_mac}
    Sleep    5
    Run Keyword And Continue On Failure    LAN1 IPv4 Ping Test
    #solve the know issue - after wake on Lan
    LAN1 Down Workaround
    Sleep    5
    Run Keyword And Continue On Failure    LAN1 IPv4 Ping Test
Case TNUT-379
    [Tags]              Test A-System and Function   wol
    [Documentation]     Giga LAN2 - Wake on LAN 
    ${dut_mac}=    LAN2 Get DUT MAC
    LAN2 Set Wake On Lan and Set DUT to Sleep
    LAN2 Wake Up DUT via Ethernet Magic Packet    ${dut_mac}
    Sleep    8
    Run Keyword And Continue On Failure    LAN2 IPv4 Ping Test
    #solve the know issue - after wake on Lan
    LAN2 Down Workaround
    Sleep    8
    Run Keyword And Continue On Failure    LAN2 IPv4 Ping Test
Case TNUT-142
    [Tags]              robot:skip     Test A-System and Function   
    [Documentation]     SPI Bus Loopback Test
    Spi Device Test

Case TNUT-100
    [Tags]              Test A-System and Function    
    [Documentation]     I2C bus Scanning
    I2c Bus Scanning Test

Case TNUT-34
    [Tags]              Test A-System and Function    
    [Documentation]     Audio Jack
    ...                 Share the same test case TN35, use the headphone set for test
    Audio Jack Test

Case TNUT-35
    [Tags]              robot:skip     Test A-System and Function    
    [Documentation]     Speaker headers 
    ...                 Share the same test case TNUT34, use the speaker for test
    Audio Jack Test


Case TNUT-525
    [Tags]              Test A-System and Function    
    [Documentation]     Audio Codec Sample Rate Test
    Audio Codec Sample Rate Test
Case TNUT-33 and TNUT-32
    [Tags]              Test A-System and Function    
    [Documentation]     USB2.0/3.0 Host 1/2 , USB Type-C OTG-Peripherial
    USB Devices Read and Write Test

Case TNUT-432 
    [Tags]              Test A-System and Function    
    [Documentation]     On Board SDCARD Function Test 
    SDCARD Read And Write Test

Case TNUT-129
    [Tags]              Test A-System and Function    
    [Documentation]     Disk Benchmark (eMMC) 
    Emmc Read And Write Test

Case TNUT-136
    [Tags]              Test A-System and Function   
    [Documentation]     Reset 20 times by Reset button
    ...                 Use the reboot command instaed.
    Repeat Keyword    20    Send Reboot command then Check Reboot State And Relogin
  

Case TNUT-85
    [Tags]              robot:skip     Test A-System and Function   nvme
    [Documentation]     M.2 PCIE Storage
    ...                 Key B+M Nvme Storage is required
    Nvme Info checker And Dumper
    Nvme Read and Write Test
    
Case TNUT-42
    [Tags]              Test A-System and Function   wifitest
    [Documentation]     Wifi Connectiviy - 11ac (5G BW 20/40/80Mhz) and Channel Test
    Wifi Connection test    TECHNEXION-RDTEST-5G   
    Wifi Connection test    TECHNEXION-RDTEST 
    Wifi Connection test    TECHNEXION-RDTEST-5G-WIFI6-WPA3
Case TNUT-48    
    [Tags]              Test A-System and Function    wifitest
    [Documentation]     WIFI Connection and Performance (TX)
    Wifi Iperf3 Tx Test

Case TNUT-369    
    [Tags]              Test A-System and Function    wifitest
    [Documentation]     WIFI Connection and Performance (RX)
    Wifi Iperf3 Rx Test

Case TNUT-370  
    [Tags]              Test A-System and Function    wifitest
    [Documentation]     WIFI Connection and Performance (Bi-Direction)
    Wifi Iperf3 Bidirection Test

Case TNUT-401
    [Tags]              Test A-System and Function   
    [Documentation]     WLAN - Interface UP/DOWN
    WIFI Init State Check
    WIFI Interface Down Test
    WIFI Interface Up Test

Case TNUT-50
    [Tags]              Test A-System and Function    wifipm
    [Documentation]     WIFI PM suspend/resume test
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    Sleep    3
    Wifi Interface Check

Case TNUT-130
    [Tags]              Test A-System and Function    mem
    [Documentation]     GPU Benchmark(list GPU Library version)
    3D Glmark Benchmark Test

Case TNUT-774
    [Tags]              Test A-System and Function    mem
    [Documentation]     Memory Test - memtester - fixed mem size
    Repeat Keyword    5       Memtester Test 

Case TNUT-172
    [Tags]              Test A-System and Function    mem
    [Documentation]     Memory stress Test - stressapptest 
    Stressapptest Test      43200

Case TNUT-25
    [Tags]              Test A-System and Function    pwr
    [Documentation]     System Boot Time Test 
    Power Cycle And Relogin

Case TNUT-63
    #Refer to Bluetooth_test.robot
    [Tags]              Test A-System and Function    bluetooth
    [Documentation]     Bluetooth A2DP Source/Sink
    Bluetooth Speaker Connect
    Kernel Check Play
    Purge BT A2DP connection
Case TNUT-851
    [Tags]              Test A-System and Function    Bluetooth
    [Documentation]     Bluetooth BLE Throughput 1M PHY 
    BLE throughput Test  
Case TNUT-159
    #Refer to Power_Cycle_test.robot
    [Tags]              Test A-System and Function    
    [Documentation]     Software Shutdown
    SerialLibrary.Write Data    poweroff${\n}
    Sleep    1
    ${poweroff_log}=    SerialLibrary.Read Until    ${PWR_DOWN_KEYWORD}
    Log    ${poweroff_log}
    Should Contain    ${poweroff_log}    ${PWR_DOWN_KEYWORD}
    Power Cycle And Relogin

Case TNUT-146
    #Refer to Power_Cycle_test.robot
    [Tags]              Test A-System and Function    restart
    [Documentation]     System Cold Boot (Power Cycle) - 20 times
    Repeat Keyword    20    Power Cycle And Relogin

Case TNUT-56
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip     Test A-System and Function    wifiap
    [Documentation]     WIFI AP mode configuration with connmanctl
    Wifi Tether Mode Activate
    sleep    3
    Wifi Client Connect Test
    Verify Remote Connected IP
    #Get Tester Wifi Device Mac Id
    #Get Tester Wifi Connention hashkey
    sleep   5
    Tester Wifi Connection Setting Purge
    Wifi Tether Mode Deactivate
    
    
Case TNUT-222
    #Refer to IO_operation_on_multi_core_Stress_NG.robot
    [Tags]              Test A-System and Function    stress
    [Documentation]     StressNG for 12hrs 
    StressNG Test    43200


Case TNUT-176
    [Tags]              Test A-System and Function    stress
    [Documentation]     GPU Test Glmark2 for 12hrs 
    GLMark2 Test    43200


Case TNUT-125
    [Tags]              robot:skip     Test A-System and Function    GPU   
    [Documentation]     Video Decode
    Video Decode Test
Case TNUT-126
    [Tags]              robot:skip     Test A-System and Function    GPU    
    [Documentation]     Video Encode
    Video Encode Test
Case TNUT-196
    [Tags]              Test A-System and Function    stress
    [Documentation]     LAN Interface up / down stress test 
    LAN Interface UP DOWN 500 times    
    
    
#Case TNUT-204
    #[Tags]              Test A-System and Function    stress
    #[Documentation]     USB device detect stress test 
    #Power ON_OFF And USB detection Test    500 

Case TNUT-208
    [Tags]              Test A-System and Function    stress
    [Documentation]     SW reboot stress with full device test 
    Full device reboot    20

Case TNUT-215
    [Tags]              Test A-System and Function    stress
    [Documentation]     Full_Device_Power_ON_OFF_Test
    Full device ON OFF    10
    

Case TNUT-216
    [Tags]              Test A-System and Function    stress
    [Documentation]     Full Device suspend / wake up Test
    Full device Suspend Wake Up Test    20
Case TNUT-735
    [Tags]              Test A-System and Function    camera
    [Documentation]     Camera Test-TEVS-AR0234
    Camera-TEVS-AR0234

Case TNUT-177 
    [Tags]              Test A-System and Function    stress  
    [Documentation]     WIFI Stress 12H TX
    Start WIFI stress    43200

Case TNUT-386
    [Tags]              Test A-System and Function    stress  
    [Documentation]     LAN Stress 12H Bidir (LAN1/LAN2)
    Start LAN1 stress Bidir
    # Sleep    3
    Start LAN2 stress Bidir

Case TNUT-185
    [Tags]              Test A-System and Function    stress  
    [Documentation]     WLAN Interface UP DOWN Stress 500 times
    
    WLAN Interface UP DOWN 500 times    

Case TNUT-167
    [Tags]              Test A-System and Function    stress  
    [Documentation]     CPU(50%) + Memory(5%) + GPU(5%) + Wi-Fi Stress Test (12 hours)
    Start CPU MEM GPU WIFI stress    43200



Case TNUT-870 
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - idle mode
    Power Consumption with Idle Mode

Case TNUT-871
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - Suspend Mode
    Power Consumption with Suspend Mode

Case TNUT-872
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - with CPU 100% Load 
    Power Consumption with CPU Load

Case TNUT-873
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - - with GPU Load
    Power Consumption with GPU running
