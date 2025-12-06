*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_IMX93 _ EDM_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM_IMX93 with EDM-WB_APT_REG.robot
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
...     AND     Reset Power Report




Test Setup       Run Keywords     Open Serial Port    
...    AND    SSH Open Connection And Log In    
...    AND    Debian Autologin  #For Debian
...    AND    Bracketed Paste Mode Check  #For Debian
...    AND    Initial Network Settings    ${TEST_TAGS}
...    AND    Change Console Log Level
...    AND    Alsamixer init    ${TEST_TAGS}     #For Debian
...    AND    Debian user Login  ${TEST_TAGS}    #For Debian

Test Teardown    Run Keywords   Debian user Logout     ${TEST_TAGS}     #For Debian
...    AND     Close Serial Port       
...    AND     SSH Close All Connections 
...    AND     Power Measure    ${TEST_TAGS}
  

#Suite Teardown    Run Keyword     Power Measure    ${TEST_TAGS}
*** Variables ***
#${SERIAL_PORT}      /dev/ttyS0
#${TERMINATOR}       root@edm-g-imx8mp:~#

*** Keywords ***
##

*** Test Cases ***
Case TNUT-219
    [Tags]             eMMC Flash Tool Test
    [Documentation]     dd command - Linux
    #SerialLibrary.Close Port
    Perform Flash Image Process with dd
    SerialLibrary.Open Port
    
Case TNUT-222
    [Tags]              eMMC Flash Tool Test
    [Documentation]     bmaptool - Linux
    #SerialLibrary.Close Port
    Perform Flash Image Process with Bmaptool
    SerialLibrary.Open Port
Case TNUT-1
    [Tags]              Test A-System and Function    System    
    [Documentation]     SOM and baseboard Information
    System Info Check  
    
Case TNUT-111
    [Tags]              Test A-System and Function    System
    [Documentation]     Watch Dog Timer
    Enable The Watchdog Via Devfs
    Trigger The Watchdog Via Test Commandline

Case TNUT-113
    #Refer to Power_Cycle_test.robot
    [Tags]              Test A-System and Function    System
    [Documentation]     Software Shutdown
    SerialLibrary.Write Data    poweroff${\n}
    Sleep    1
    ${poweroff_log}=    SerialLibrary.Read Until    ${PWR_DOWN_KEYWORD}
    Log    ${poweroff_log}
    Should Contain    ${poweroff_log}    ${PWR_DOWN_KEYWORD}
    Power Cycle And Relogin

Case TNUT-15
    [Tags]              Test A-System and Function    System   
    [Documentation]     UART console check
    Check Console State Dmesg
    Check Console ID in virtual filesystem directory

Case TNUT-112
    [Tags]              Test A-System and Function    System
    [Documentation]     Software reboot
    Send Reboot command then Check Reboot State And Relogin

Case TNUT-3 and TNUT-114 
    [Tags]              Test A-System and Function    System
    [Documentation]     Enter Uboot Mode and Uboot boot Test 
    Enter Uboot Mode then Check Uboot prompt and boot

Case TNUT-142
    [Tags]              Test A-System and Function    System  
    [Documentation]     GPIO-LED - LED5
    GPIO_LED_Test

Case TNUT-162
    [Tags]              Test A-System and Function    System
    [Documentation]     GPIO - PINS mapping correctness 
    Dump GPIO Port Mapping info

Case TNUT-13    
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Suspend/Resume and check ethernet function
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    Sleep    10
    LAN1 Ethernet Interface Check
    Sleep    2
    LAN2 Ethernet Interface Check
    
Case TNUT-5
    [Tags]              Test A-System and Function    Ethernet   
    [Documentation]     MAC ID check
    LAN1 Ethernet MAC Check
    LAN2 Ethernet MAC Check
    WIFI MAC Check
    BT MAC Check

Case TNUT-6 
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN1 - Ethernet Interface UP/DOWN
    LAN1 Interface DOWN Test
    LAN1 Interface UP Test
Case TNUT-129
    [Tags]              Test A-System and Function     Ethernet  
    [Documentation]     Giga LAN2 - Ethernet Interface UP/DOWN
    LAN2 Interface DOWN Test
    LAN2 Interface UP Test
Case TNUT-140
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Bluetooth - Interface UP/DOWN
    BT Init State Check
    BT Interface Down Test
    BT Interface Up Test

Case TNUT-7    
    [Tags]              Test A-System and Function       Ethernet
    [Documentation]     Giga LAN1 - DHCP, ICMP Ping (IPv4)
    LAN1 IPv4 Ping Test
Case TNUT-130    
    [Tags]              Test A-System and Function       Ethernet
    [Documentation]     Giga LAN2 - DHCP, ICMP Ping (IPv4)
    LAN2 IPv4 Ping Test
Case TNUT-8    
    [Tags]              Test A-System and Function       Ethernet
    [Documentation]     Giga LAN1 - DHCP, ICMP Ping (IPv6)
    LAN1 IPv6 Ping Test
Case TNUT-131    
    [Tags]              Test A-System and Function       Ethernet
    [Documentation]     Giga LAN2 - DHCP, ICMP Ping (IPv6)
    LAN2 IPv6 Ping Test
Case TNUT-9 and TNUT-19
    [Tags]              Test A-System and Function      Ethernet
    [Documentation]     Giga LAN1 - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    LAN1 Set 10Mb Test
    LAN1 Set 100Mb Test
    LAN1 Set 1000Mb Test
Case TNUT-132 and TNUT-136
    [Tags]              Test A-System and Function      Ethernet
    [Documentation]     Giga LAN2 - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    LAN2 Set 10Mb Test
    LAN2 Set 100Mb Test
    LAN2 Set 1000Mb Test
Case TNUT-11
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN1 - TX Ethernet performance (upload)    
    LAN1 ETH Iperf3 Tx Test
Case TNUT-134
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN2 - TX Ethernet performance (upload)    
    LAN2 ETH Iperf3 Tx Test
Case TNUT-125
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN1 - RX Ethernet performance (Download)    
    LAN1 ETH Iperf3 Rx Test
Case TNUT-208
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN2 - RX Ethernet performance (Download)    
    LAN2 ETH Iperf3 Rx Test

Case TNUT-126
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN1 - TX/RX Ethernet performance (Bi-Direction)    
    LAN1 ETH Iperf3 Bidirection Test
Case TNUT-209
    [Tags]              Test A-System and Function     Ethernet
    [Documentation]     Giga LAN2 - TX/RX Ethernet performance (Bi-Direction)    
    LAN2 ETH Iperf3 Bidirection Test
Case TNUT-12
    [Tags]              Test A-System and Function   Ethernet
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
Case TNUT-135
    [Tags]              Test A-System and Function   Ethernet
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

Case TNUT-28/29/532
    [Tags]              Test A-System and Function    Wireless
    [Documentation]     Wifi Connectiviy - 11ac (5G BW 20/40/80Mhz) and Channel Test
    Wifi Connection test    TECHNEXION-RDTEST-5G  
    Wifi Connection test    TECHNEXION-RDTEST
    Wifi Connection test    TECHNEXION-RDTEST-5G-WIFI6-WPA3   

Case TNUT-30    
    [Tags]              Test A-System and Function    Wireless
    [Documentation]     WIFI Connection and Performance (TX)
    Wifi Iperf3 Tx Test

Case TNUT-127    
    [Tags]              Test A-System and Function    Wireless     
    [Documentation]     WIFI Connection and Performance (RX)
    Wifi Iperf3 Rx Test

Case TNUT-128 
    [Tags]              Test A-System and Function    Wireless     
    [Documentation]     WIFI Connection and Performance (Bi-Direction)
    Wifi Iperf3 Bidirection Test

Case TNUT-139
    [Tags]              Test A-System and Function    Wireless  
    [Documentation]     WLAN - Interface UP/DOWN
    WIFI Init State Check
    WIFI Interface Down Test
    WIFI Interface Up Test

Case TNUT-32
    [Tags]              Test A-System and Function    Wireless    
    [Documentation]     WIFI PM suspend/resume test
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    Sleep    3
    Wifi Interface Check

Case TNUT-CAM CSI1 Test
    [Tags]              Test A-System and Function    CSI - Camera    RequiresDebianUser
    [Documentation]     TEVS Camera Test For All TEVS/VLS
    CSI Cam Test    CSI1     1-0048    mxc_isi.0
    Vizion Control Test    mxc_isi.0

Case TNUT-CAM CSI2 Test
    [Tags]              robot:skip    Periperials    CSI - Camera
    [Documentation]     TEVS Camera Test For All TEVS/VLS
    CSI Cam Test    CSI2    4-0048    mxc_isi.1
    Vizion Control Test    mxc_isi.1


Case TNUT-100
    [Tags]              robot:skip     Test A-System and Function    SPI Interface
    [Documentation]     SPI Bus Loopback Test
    Spi Device Test

Case TNUT-54 and TNUT-55
    [Tags]              Test A-System and Function    I2C Interface
    [Documentation]     I2C bus Scanning / I2C EEPROM read/write
    I2c Bus Scanning Test
    I2C EEPROM Write All Zero
    I2C EEPROM read
    I2C EEPROM Write All Ones
    I2C EEPROM Value Verification
    Print I2C Test HTML Table
Case TNUT-105
    [Tags]              Test A-System and Function    CAN Interface
    [Documentation]     CAN BUS - transmission
    #Check CAN Nodes
    Classic Canbus Test
Case TNUT-200
    [Tags]              Test A-System and Function    CAN Interface
    [Documentation]     CAN FD BUS - transmission
    #Check CAN Nodes
    CANFD Test

Case TNUT-22
    [Tags]              Test A-System and Function    Audio Codec    
    [Documentation]     Audio Jack
    ...                 Share the same test case TNUT-23, use the headphone set for test
    Audio Jack Test

Case TNUT-196
    [Tags]              Test A-System and Function    Audio Codec
    [Documentation]     Audio Codec Sample Rate Test
    Audio Codec Sample Rate Test

Case TNUT-23
    [Tags]              robot:skip    Test A-System and Function    Audio Codec
    [Documentation]     Speaker headers 
    ...                 Share the same test case TNUT-22, use the speaker for test                       
    Audio Jack Test

Case TNUT-68
    [Tags]              robot:skip    Test A-System and Function    HDMI 
    [Documentation]     HDMI-audio
    HDMI Audio Test

Case TNUT-20 and TNUT-21
    [Tags]              Test A-System and Function    Peripherals - USB
    [Documentation]     USB2.0/3.0 Host 1/2 , USB Type-C OTG-Peripherial
    USB Devices Read and Write Test 
Case TNUT-432 
    [Tags]              Test A-System and Function    Peripherals - SDCARD
    [Documentation]     On Board SDCARD Function Test 
    SDCARD Read And Write Test

Case TNUT-117
    [Tags]              Test A-System and Function    System - EMMC
    [Documentation]     Disk Benchmark (eMMC) 
    Emmc Read And Write Test 

Case TNUT-85
    [Tags]              robot:skip     Test A-System and Function    Peripherals - NVME
    [Documentation]     M.2 PCIE Storage
    ...                 Key B+M Nvme Storage is required
    Nvme Info checker And Dumper
    Nvme Read and Write Test
    
Case TNUT-25
    [Tags]              Test A-System and Function     System   
    [Documentation]     System Boot Time Test 
    Power Cycle And Relogin

Case TNUT-63
    #Refer to Bluetooth_test.robot
    [Tags]              Test A-System and Function    Bluetooth     RequiresDebianUser
    [Documentation]     Bluetooth A2DP Source/Sink
    Kernel Check SW Select
    Bluetooth Speaker Connect
    Kernel Check Play
    Purge BT A2DP connection
    
Case TNUT-851
    [Tags]              Test A-System and Function    Bluetooth
    [Documentation]     Bluetooth BLE Throughput 1M PHY 
    BLE throughput Test

Case TNUT-90
    [Tags]              Test A-System and Function    Benchmark
    [Documentation]     CPU Benchmark
    Run CPU benchmark Command  

Case TNUT-92
    [Tags]              Test A-System and Function    Benchmark    RequiresDebianUser
    [Documentation]     GPU Benchmark(list GPU Library version)
    3D Glmark Benchmark Test

Case TNUT-91
    [Tags]              robot:skip      Test A-System and Function    Benchmark
    [Documentation]     Memory Benchmark
    Run memory benchmark Command 

Case TNUT-327
    [Tags]              Test A-System and Function    Memory    
    [Documentation]     Memory Test - memtester - fixed mem size
    Memtester Test 
    
Case TNUT-512
    [Tags]              Test D-Miscellanous Functional Test    Software
    [Documentation]     SSH connection
    SSH connection test


Case TNUT-94
    [Tags]              Test A-System and Function    System 
    [Documentation]     Reset 20 times by Reset button
    ...                 Use the reboot command instaed.
    Repeat Keyword    20    Send Reboot command then Check Reboot State And Relogin

Case TNUT-104
    #Refer to Power_Cycle_test.robot
    [Tags]              Test A-System and Function      System  
    [Documentation]     System Cold Boot (Power Cycle) - 20 times
    Repeat Keyword    20    Power Cycle And Relogin

Case TNUT-88
    [Tags]              robot:skip     Test A-System and Function    GPU      RequiresDebianUser 
    [Documentation]     Video Decode
    Video Decode Test
Case TNUT-89
    [Tags]              robot:skip     Test A-System and Function    GPU      RequiresDebianUser  
    [Documentation]     Video Encode
    Video Encode Test


Case TNUT-870 
    [Tags]              Test D-Miscellanous Functional Test    Power Consumption
    [Documentation]     Power Consumption Measurement - idle mode
    Power Consumption with Idle Mode
    
Case TNUT-871
    [Tags]              Test D-Miscellanous Functional Test     Power Consumption
    [Documentation]     Power Consumption Measurement - Suspend Mode
    Power Consumption with Suspend Mode
   
Case TNUT-872
    [Tags]              Test D-Miscellanous Functional Test     Power Consumption
    [Documentation]     Power Consumption Measurement - with CPU 100% Load 
    Power Consumption with CPU Load
   
Case TNUT-873
    [Tags]              Test D-Miscellanous Functional Test     RequiresDebianUser    Power Consumption
    [Documentation]     Power Consumption Measurement - - with GPU Load
    Power Consumption with GPU running
Case TNUT-689
    [Tags]              Test D-Miscellanous Functional Test    RequiresDebianUser
    [Documentation]      Check VizionSDK & VizionViewer tools
    Check VizionViewer SDK packages

Case TNUT-33
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip    Test A-System and Function    WLANFeature
    [Documentation]     WIFI AP mode configuration with connmanctl
    Wifi Tether Mode Activate
    sleep    3
    Wifi Client Connect Test
    sleep   5
    Tester Wifi Connection Setting Purge
    Wifi Tether Mode Deactivate

Case TNUT-34
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip    Test A-System and Function    WLANFeature    
    [Documentation]     WIFI concurrenct mode test with connmanctl
    Disable the Ethernet Connection
    Enable the wifi Connection
    sleep    1
    Wifi Tether Mode Activate
    sleep    10
    Wifi Client Connect Test
    sleep    5
    Tester Wifi Connection Setting Purge
    Wifi Tether Mode Deactivate
    Enable the Ethernet Connection



Case TNUT-50/184
    [Tags]              Test A-System and Function    WWAN
    [Documentation]     M.2 PCIE 4G/5G LTE Module 
    LTE Modem test with ModemManager
    # Note that it should run twice since the 5G card (Quectel RM500Q-AE) will face modem ID change while issuing unlock command 

Case TNUT-66/73/74/75
    [Tags]              Test A-System and Function      RequiresDebianUser  
    [Documentation]     LVDS Display 
    LVDS Test

Case TNUT-520/522/525
    [Tags]              Test A-System and Function      RequiresDebianUser  
    [Documentation]     TTL Display 
    TTL Test