*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_G_8MM _ EDM_G_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM-G-8MM_with_EDM-G-WB_APT_REG.robot
 Author            : lancey 
 Date created      : 20250218
=========================================================================
*** Settings ***
Library           Collections
Library           String
Library           Process

#include resource
Resource          ../Resources/Common_Params.robot

Suite Setup       Run Keywords     Initial SERIAL PORT SET 
#...     AND     Debian Autologin


# ...    AND     SSH Open Connection And Log In  

# Suite Teardown    Run Keywords    Close Serial Port       AND     
# ...    SSH Close All Connections 


Test Setup       Run Keywords     Open Serial Port    
...    AND    SSH Open Connection And Log In    
...    AND    Debian Autologin  #For Debian
...    AND    Bracketed Paste Mode Check  #For Debian
...    AND    Initial Network Settings    ${TEST TAGS}
...    AND    Change Console Log Level
...    AND    Alsamixer init    ${TEST TAGS}     #For Debian
...    AND    Debian user Login  ${TEST TAGS}    #For Debian
#

Test Teardown    Run Keywords   Debian user Logout     ${TEST_TAGS}     #For Debian
...    AND     Close Serial Port       
...    AND     SSH Close All Connections 

  


*** Variables ***
#${SERIAL_PORT}      /dev/ttyS0
#${TERMINATOR}       root@edm-g-imx8mp:~#

*** Keywords ***
##

    
*** Test Cases ***
Option1_Load Image from Jenkins Server
    [Tags]              LoadImage
    [Documentation]     Download Test Image from Jenkins Server
    Download Jenkins Image From Selenium

Option2_Load Image from Jenkins Server
    [Tags]              robot:skip     LoadImage
    [Documentation]     Download Test Image from Jenkins Server
    Download Image From Remote Server Using SCP
Case TNUT-219
    [Tags]              eMMC Flash Tool Test
    [Documentation]     dd command - Linux
    SerialLibrary.Close Port
    Perform Flash Image Process with dd
    SerialLibrary.Open Port
    
Case TNUT-222
    [Tags]              eMMC Flash Tool Test
    [Documentation]     bmaptool - Linux
    SerialLibrary.Close Port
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
    [Tags]              Test A-System and Function    Network
    [Documentation]     Suspend/Resume and check ethernet function
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    Sleep    3
    Ethernet Interface Check
    
Case TNUT-5
    [Tags]              Test A-System and Function    Network   
    [Documentation]     MAC ID check
    Ethernet MAC Check
    WIFI MAC Check
    BT MAC Check

Case TNUT-6 
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Giga LAN - Ethernet Interface UP/DOWN
    ETH Interface DOWN Test
    ETH Interface UP Test

Case TNUT-140
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Bluetooth - Interface UP/DOWN
    BT Init State Check
    BT Interface Down Test
    BT Interface Up Test

Case TNUT-7    
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Giga LAN - DHCP, ICMP Ping (IPv4)
    IPv4 Ping Test

Case TNUT-8    
    [Tags]              Test A-System and Function    Ethernet
    [Documentation]     Giga LAN - DHCP, ICMP Ping (IPv6)
    IPv6 Ping Test

Case TNUT-9 and TNUT 19
    [Tags]              Test A-System and Function    Ethernet  
    [Documentation]     Giga LAN - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    Set 10Mb Test
    Set 100Mb Test
    Set 1000Mb Test

Case TNUT-11
    [Tags]              Test A-System and Function    Ethernet         
    [Documentation]     Giga LAN - TX Ethernet performance (upload)    
    ETH Iperf3 Tx Test

Case TNUT-125
    [Tags]              Test A-System and Function    Ethernet     
    [Documentation]     Giga LAN - RX Ethernet performance (Download)    
    ETH Iperf3 Rx Test

Case TNUT-126
    [Tags]              Test A-System and Function    Ethernet     
    [Documentation]     Giga LAN - TX/RX Ethernet performance (Bi-Direction)    
    ETH Iperf3 Bidirection Test

Case TNUT-12
    [Tags]              Test A-System and Function    Ethernet   
    [Documentation]     Giga LAN - Wake on LAN 
    ${dut_mac}=    Get DUT MAC
    Set Wake On Lan and Set DUT to Sleep
    Wake Up DUT via Ethernet Magic Packet    ${dut_mac}
    Sleep    5  #fine tune for IMX8MM
    Run Keyword And Continue On Failure    IPv4 Ping Test
    #solve the know issue - after wake on Lan
    Eth Down Workaround
    Sleep    5
    Run Keyword And Continue On Failure    IPv4 Ping Test

Case TNUT-28
    [Tags]              Test A-System and Function    Wireless
    [Documentation]     Wifi Connectiviy - 11ac (5G BW 20/40/80Mhz) and Channel Test
        
    Wifi Connection test    TECHNEXION-RDTEST
    Wifi Connection test    TECHNEXION-RDTEST-5G-WIFI6-WPA3 
    Wifi Connection test    TECHNEXION-RDTEST-5G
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
    CSI Cam Test    1-0048   
   #Vizion Control Test    1-0048
    

Case TNUT-CAM CSI2 Test
    [Tags]              robot:skip    Periperials    CSI - Camera
    [Documentation]     TEVS Camera Test For All TEVS/VLS
    CSI Cam Test    CSI2     video1    4-0048    mxc_isi.1
    Vizion Control Test    video1


Case TNUT-100
    [Tags]              Test A-System and Function    SPI Interface
    [Documentation]     SPI Bus Loopback Test
    #Spi Device Test
    Git Clone SPI and Test
    Print SPI Test HTML Table
Case TNUT-54 and TNUT 55
    [Tags]              Test A-System and Function    I2C Interface
    [Documentation]     I2C bus Scanning / I2C EEPROM read/write
    I2c Bus Scanning Test
    I2C EEPROM Write All Zero
    I2C EEPROM read
    I2C EEPROM Write All Ones
    I2C EEPROM Value Verification
    Print I2C Test HTML Table
Case TNUT-105
    [Tags]              robot:skip     Test A-System and Function    CAN Interface
    [Documentation]     CAN BUS - transmission
    #Check CAN Nodes
    Classic Canbus Test
Case TNUT-22
    [Tags]              Test A-System and Function    Audio Codec    RequiresDebianUser    
    [Documentation]     Audio Jack
    ...                 Share the same test case TN35, use the headphone set for test
    Audio Jack Test

Case TNUT-196
    [Tags]              Test A-System and Function    Audio Codec    RequiresDebianUser
    [Documentation]     Audio Codec Sample Rate Test
    Audio Codec Sample Rate Test

Case TNUT-23
    [Tags]              Test A-System and Function    Audio Codec    RequiresDebianUser
    [Documentation]     Speaker headers 
    ...                 Share the same test case TNPT34, use the speaker for test                       
    Audio Jack Test

Case TNUT-68
    [Tags]              robot:skip    Test A-System and Function    HDMI 
    [Documentation]     HDMI-audio
    HDMI Audio Test

Case TNUT-20 and TNUT-21
    [Tags]              Test A-System and Function    Peripherals - USB
    [Documentation]     USB2.0/3.0 Host 1/2 , USB Type-C OTG-Peripherial
    USB Devices Read and Write Test 
Case TNUT-151 
    [Tags]              Test A-System and Function    Peripherals - SDCARD
    [Documentation]     On Board SDCARD Function Test 
    SDCARD Read And Write Test

Case TNUT-117
    [Tags]              Test A-System and Function    System - EMMC
    [Documentation]     Disk Benchmark (eMMC) 
    Emmc Read And Write Test 

Case TNUT-49
    [Tags]              Test A-System and Function    Peripherals - NVME
    [Documentation]     M.2 PCIE Storage
    ...                 Key B+M Nvme Storage is required
    Nvme Info checker And Dumper
    Nvme Read and Write Test
    
Case TNUT-14
    [Tags]              Test A-System and Function     System   
    [Documentation]     System Boot Time Test 
    Power Cycle And Relogin

Case TNUT-36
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
    [Tags]              Test A-System and Function    Benchmark     RequiresDebianUser  
    [Documentation]     GPU Benchmark(list GPU Library version)
    3D Glmark Benchmark Test
Case TNUT-91
    [Tags]              Test A-System and Function    Benchmark
    [Documentation]     Memory Benchmark
    Run memory benchmark Command 

Case TNUT-774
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
    Repeat Keyword    20   Send Reboot command then Check Reboot State And Relogin

Case TNUT-146
    #Refer to Power_Cycle_test.robot
    [Tags]              Test A-System and Function      System  
    [Documentation]     System Cold Boot (Power Cycle) - 20 times
    Repeat Keyword    20    Power Cycle And Relogin

Case TNUT-88
    [Tags]              Test A-System and Function    GPU     RequiresDebianUser  
    [Documentation]     Video Decode
    Video Decode Test
Case TNUT-89
    [Tags]              Test A-System and Function    GPU     RequiresDebianUser   
    [Documentation]     Video Encode
    Video Encode Test

Case TNUT-70
    [Tags]              robot:skip    Test A-System and Function
    [Documentation]     HDMI EDID 
    Parse HDMI EDID
    Cur Resolution Check
    Stop the weston service
    Color Bar Test
    Sleep    3
    Start the weston service

Case TNUT-145/146
    [Tags]              robot:skip    Test A-System and Function
    [Documentation]     HDMI LCD Display - Play Video & Glmark 
    GPU Short Test Play
    VPU Short Test Clip Play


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
    [Tags]              Test D-Miscellanous Functional Test     RequiresDebianUser 
    [Documentation]     Power Consumption Measurement - - with GPU Load
    Power Consumption with GPU running

Case TNUT-324
    [Tags]              Test D-Miscellanous Functional Test     RequiresDebianUser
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


Case TNUT-103
    #Refer to PWM_Test.robot
    [Tags]              Test A-System and Function    PWM    
    [Documentation]     PWM
    Enable PWM Folders

TNUT-50/TNUT-184
    [Tags]              robot:skip     Test A-System and Function    WWAN
    [Documentation]     M.2 PCIE 4G/5G LTE Module 
    LTE Modem test with ModemManager

Case TNUT-147
    [Tags]              robot:skip     Test A-System and Function    VH40-UART
    [Documentation]     Reserved UART Function Check
    Open Test Uart Port
    Send Test Pattern to Ext Uart Test
    Receive Test Pattern from Ext Uart Test
    Close Test Uart Port


Case TNUT-102
    [Tags]              robot:skip     Test A-System and Function    System-GPIO
    [Documentation]     GPIO
    #Initialize GPIO Environment
    GPIO Pin IO Verification

Case TNUT-66/68/73/74/75
    [Tags]              Test A-System and Function    RequiresDebianUser   
    [Documentation]     LVDS Display 
    LVDS Test