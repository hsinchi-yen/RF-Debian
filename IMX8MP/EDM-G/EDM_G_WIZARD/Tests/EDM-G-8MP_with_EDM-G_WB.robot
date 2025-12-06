*** Comments ***
=========================================================================
 Copyright 2024 Technexion Ltd.
 DUT               : EDM_G_8MP _ EDM_G_WB
 Purpose           : Regresson Test for Essential Functionality 
 Script name       : EDM_G_8MP_n_EDM_G_WB.robot
 Author            : lancey 
 Date created      : 20240603
=========================================================================
*** Settings ***
Library           Collections
Library           String
Library           Process
 
#include resource
Resource          ../Resources/Common_Params.robot

Suite Setup       Run Keywords     Open Serial Port
 ...    AND    SSH Open Connection And Log In     

 
Test Setup      Run Keywords    Abort Previous Operations
#...    AND    Debian Autologin  #For Debian
...    AND    Bracketed Paste Mode Check  #For Debian
...    AND    Initial Network Settings    ${TEST_TAGS}
...    AND    Change Console Log Level
...    AND    Alsamixer init    ${TEST_TAGS}     #For Debian
#...    AND    Debian user Login  ${TEST_TAGS}    #For Debian

#Test Teardown    Run Keywords   Debian user Logout     ${TEST_TAGS}     #For Debian

Suite Teardown    Run Keywords    Close Serial Port  
...    AND    SSH Close All Connections


*** Variables ***
#most of the variables are refer to Common_Params.robot

*** Keywords ***
#most of the keywords are refer to Common_Params.robot

*** Test Cases ***
Case TNUT-120 and TNUT-369
   [Tags]              LoadImage
   [Documentation]     Test A-System and Function    dd command - Linux / eMMC Flash Tool Test, Auto resizing filesystem
   SerialLibrary.Close Port
   Perform Flash Image Process with dd
   Debian Autologin
   SerialLibrary.Open Port
    
Case TNUT-222 and TNUT-369
    [Tags]              LoadImage
    [Documentation]     Test A-System and Function    bmaptool - Linux / eMMC Flash Tool Test, Auto resizing filesystem
    SerialLibrary.Close Port
    Sleep    1
    Perform Flash Image Process with Bmaptool
    Debian Autologin
    SerialLibrary.Open Port

Case TNUT-1
    [Tags]              System
    [Documentation]     Test A-System and Function    SOM and baseboard Information
    System Info Check

Case TNUT-111
    [Tags]              System
    [Documentation]     Test A-System and Function    Watch Dog Timer
    Enable The Watchdog Via Devfs
    Trigger The Watchdog Via Test Commandline

Case TNUT-112
    #Refer to Power_Cycle_test.robot
    [Tags]              System
    [Documentation]     Test A-System and Function    Software Shutdown
    SerialLibrary.Write Data    sudo poweroff${\n}
    Sleep    1
    ${poweroff_log}=    SerialLibrary.Read Until    ${PWR_DOWN_KEYWORD}
    Log    ${poweroff_log}
    Should Contain    ${poweroff_log}    ${PWR_DOWN_KEYWORD}
    Power Cycle And Relogin

Case TNUT-15
    [Tags]              System-Console
    [Documentation]     Test A-System and Function    UART console check
    Check Console State Dmesg
    Check Console ID in virtual filesystem directory

Case TNUT-114
    [Tags]              System-uBoot
    [Documentation]     Test A-System and Function    Enter Uboot Mode and Uboot boot Test
    Enter Uboot Mode then Check Uboot prompt and boot

Case TNUT-142
    [Tags]              System-GPIO LED
    [Documentation]     Test A-System and Function    GPIO-LED - LED5
    GPIO_LED_Test

Case TNUT-162
    [Tags]              System-GPIO
    [Documentation]     Test A-System and Function    GPIO - PINS mapping correctness
    Dump GPIO Port Mapping info

Case TNUT-CAM CSI1 Test
    [Tags]              CSI - Camera
    [Documentation]     Test A-System and Function    TEVS Camera Test For All TEVS/VLS
    CSI Cam Test    CSI1     1-0048    mxc_isi.0
    Vizion Control Test    mxc_isi.0

Case TNUT-CAM CSI2 Test
    [Tags]              CSI - Camera
    [Documentation]     Test A-System and Function    TEVS Camera Test For All TEVS/VLS
    CSI Cam Test    CSI2    4-0048    mxc_isi.1
    Vizion Control Test    mxc_isi.1

Case TNUT-100
    [Tags]              SPI Interface
    [Documentation]     Test A-System and Function    SPI Bus Loopback Test
    Git Clone SPI and Test
    Print SPI Test HTML Table

Case TNUT-54 and TNUT-55
    [Tags]              I2C Interface
    [Documentation]     Test A-System and Function    I2C bus Scanning / I2C EEPROM read/write
    I2c Bus Scanning Test
    I2C EEPROM Write All Zero
    I2C EEPROM read
    I2C EEPROM Write All Ones
    I2C EEPROM Value Verification
    Print I2C Test HTML Table

Case TNUT-105
    [Tags]              CAN Interface
    [Documentation]     Test A-System and Function    CAN BUS - transmission
    #Check CAN Nodes
    Classic Canbus Test

Case TNUT-22 And Case TNUT-23
    [Tags]              Audio Codec
    [Documentation]     Test A-System and Function    Audio Jack
    ...                 Share the same test case TN35, use the headphone set for test
    Audio Jack Test

Case TNUT-196
    [Tags]              Audio Codec
    [Documentation]     Test A-System and Function    Audio Codec Sample Rate Test
    Audio Codec Sample Rate Test

Case TNUT-38
    [Tags]              HDMI
    [Documentation]     Test A-System and Function    HDMI-audio
    HDMI Audio Test

Case TNUT-20 and TNUT-21
    [Tags]              Periperials-USB
    [Documentation]     Test A-System and Function    USB2.0/3.0 Host 1/2 , USB Type-C OTG-Peripherial
    USB Devices Read and Write Test

Case TNUT-151
    [Tags]              Periperials-SDCARD
    [Documentation]     Test A-System and Function    On Board SDCARD Function Test
    SDCARD Read And Write Test

Case TNUT-117
    [Tags]              EMMC Storage
    [Documentation]     Test A-System and Function    Disk Benchmark (eMMC)
    Emmc Read And Write Test

Case TNUT-49
    [Tags]              Periperials-NVME
    [Documentation]     Test A-System and Function    M.2 PCIE Storage
    ...                 Key B+M Nvme Storage is required
    Nvme Info checker And Dumper
    Nvme Read and Write Test

Case TNUT-5
    [Tags]              Network
    [Documentation]     Test A-System and Function    MAC ID check
    Ethernet MAC Check
    WIFI MAC Check
    BT MAC Check

Case TNUT-6
    [Tags]              Network
    [Documentation]     Test A-System and Function    Giga LAN - Ethernet Interface UP/DOWN
    ETH Interface DOWN Test
    ETH Interface UP Test

Case TNUT-140
    [Tags]              Network
    [Documentation]     Test A-System and Function    Bluetooth - Interface UP/DOWN
    BT Init State Check
    BT Interface Down Test
    BT Interface Up Test

Case TNUT-7
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - DHCP, ICMP Ping (IPv4)
    IPv4 Ping Test

Case TNUT-8
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - DHCP, ICMP Ping (IPv6)
    IPv6 Ping Test

Case TNUT-9 and TNUT-19
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - Auto-Negotiation 10/100/1000 Base-T / LED indicators
    Set 10Mb Test
    ETH Iperf3 10Base Tx Test
    Set 100Mb Test
    ETH Iperf3 100Base Tx Test
    Set 1000Mb Test
    ETH Iperf3 Tx Test

Case TNUT-11
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - TX Ethernet performance (upload)
    ETH Iperf3 Tx Test

Case TNUT-125
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - RX Ethernet performance (Download)
    ETH Iperf3 Rx Test

Case TNUT-126
    [Tags]              Ethernet
    [Documentation]     Test A-System and Function    Giga LAN - TX/RX Ethernet performance (Bi-Direction)
    ETH Iperf3 Bidirection Test

Case TNUT-28
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    Wifi Connectiviy - 11ac (5G BW 20/40/80Mhz) and Channel Test
    #Connect to 5Ghz AP - TECHNEXION-RDTEST-5G
    Wifi Connection test    TECHNEXION-RDTEST-5G

Case TNUT-30
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    WIFI Connection and Performance (TX)
    Wifi Iperf3 Tx Test

Case TNUT-127
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    WIFI Connection and Performance (RX)
    Wifi Iperf3 Rx Test

Case TNUT-128
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    WIFI Connection and Performance (Bi-Direction)
    Wifi Iperf3 Bidirection Test

Case TNUT-139
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    WLAN - Interface UP/DOWN
    WIFI Init State Check
    WIFI Interface Down Test
    WIFI Interface Up Test

Case TNUT-14
    [Tags]              System
    [Documentation]     Test A-System and Function    System Boot Time Test
    Power Cycle And Relogin

Case TNUT-36
    #Refer to Bluetooth_test.robot
    [Tags]              Bluetooth
    [Documentation]     Test A-System and Function    Bluetooth A2DP Source/Sink
    Kernel Check SW Select
    Bluetooth Speaker Connect
    Kernel Check Play
    Purge BT A2DP connection
    
Case TNPT-851
    [Tags]              Bluetooth
    [Documentation]     Test A-System and Function    Bluetooth BLE Throughput 1M PHY
    Wait Until Keyword Succeeds    3x    1  BLE throughput Test

Case TNUT-33
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip    WLANFeature
    [Documentation]     Test A-System and Function    WIFI AP mode configuration with NetworkManager service
    Power Cycle And Relogin
    Wifi Tether Mode Activate
    sleep    3
    Wifi Client Connect Test
    sleep   5
    Tester Wifi Connection Setting Purge
    Wifi Tether Mode Deactivate

Case TNUT-34
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip    WLANFeature
    [Documentation]     Test A-System and Function    WIFI TETHER/Concurrent mode configuration with NetworkManager service
    Power Cycle And Relogin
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

Case TNUT-90
    [Tags]              Benchmark
    [Documentation]     Test A-System and Function    CPU Benchmark
    Run CPU benchmark Command

Case TNUT-92
    [Tags]              Benchmark
    [Documentation]     Test A-System and Function    GPU Benchmark(list GPU Library version)
    #3D Glmark Benchmark Test
    3D Glmark Benchmark Test And Get Score


Case TNUT-91
    [Tags]              Benchmark
    [Documentation]     Test A-System and Function    Memory Benchmark
    Run memory benchmark Command

Case TNUT-327
    [Tags]              Memory
    [Documentation]     Test A-System and Function    Memory Test - memtester - fixed mem size
    Memtester Test

Case TNUT-329
    [Tags]              Memory
    [Documentation]     Test A-System and Function    Memory stress Test - stressapptest
    #Check Stressapptest Installation
    Stressapptest Test

Case TNUT-512
    [Tags]              Software
    [Documentation]     Test D-Miscellanous Functionl Test    SSH connection
    SSH connection test
    
Case TNUT-88
    [Tags]              VPU Decode
    [Documentation]     Test A-System and Function    Video Decode
    Video Decode Test
    
Case TNUT-89
    [Tags]              VPU Encode
    [Documentation]     Test A-System and Function    Video Encode
    Check RAW File
    Video Encode Test

Case TNUT-143
    [Tags]              Display-HDMI
    [Documentation]     Test A-System and Function    HDMI EDID
    Load Required Modules
    Parse HDMI EDID
    Resolution Check
    Generate Color Bar Image
    Display Color Bar Image

Case TNUT-145
    [Tags]              Display-HDMI
    [Documentation]     Test A-System and Function    HDMI LCD Display - Play Video
    VPU Short Test Clip Play

Case TNUT-146
    [Tags]              Display-HDMI
    [Documentation]     Test A-System and Function    HDMI LCD Display - Play Glmark
    #GPU Short Test Play - deprecated 
    GLMark2 Test    10

Case TNUT-13
    [Tags]              System-Syspend/Resume
    [Documentation]     Test A-System and Function    Suspend/Resume and check ethernet function
    #Wait Until Keyword Succeeds    3x    3    Set Resume DUT from Console And Set DUT to Sleep
    #Rewrite the Set Resume DUT from Console And Set DUT to Sleep keyword
    Set Resume DUT from Console
    Set DUT to Suspend handle
    Wake Up DUT from Sleep
    Sleep    3
    Ethernet Interface Check

Case TNUT-12
    [Tags]              Network
    [Documentation]     Test A-System and Function    Giga LAN - Wake on LAN
    ${dut_mac}=    Get DUT MAC
    #Set Wake On Lan and Set DUT to Sleep
    Set Wake On Lan 
    Set DUT to Suspend handle
    Wake Up DUT via Ethernet Magic Packet    ${dut_mac}
    #Sleep    5  #fine tune for IMX8MM
    Run Keyword And Continue On Failure    IPv4 Ping Test
    #solve the know issue - after wake on Lan
    Eth Down Workaround
    Sleep    5
    Run Keyword And Continue On Failure    IPv4 Ping Test

Case TNUT-32
    [Tags]              Network-Syspend/Resume
    [Documentation]     Test A-System and Function    WIFI PM suspend/resume test
    #Wait Until Keyword Succeeds    3x    3    
    #Set Resume DUT from Console And Set DUT to Sleep
    Set Resume DUT from Console
    Set DUT to Suspend handle
    Wake Up DUT from Sleep
    Sleep    3
    Wifi Interface Check

Case TNUT-94
    [Tags]              System
    [Documentation]     Test A-System and Function    Reset 20 times by Reset button
    ...                 Use the reboot command instaed.
    Repeat Keyword    10    Send Reboot command then Check Reboot State And Relogin

Case TNUT-104
    #Refer to Power_Cycle_test.robot
    [Tags]              System
    [Documentation]     Test A-System and Function    System Cold Boot (Power Cycle) - 20 times
    Repeat Keyword    10    Power Cycle And Relogin

Case TNUT-147
    [Tags]              VH40-UART
    [Documentation]     Test A-System and Function    Reserved UART Function Check
    Open Test Uart Port
    Send Test Pattern to Ext Uart Test
    Receive Test Pattern from Ext Uart Test
    Close Test Uart Port

Case TNUT-102
    [Tags]              System-GPIO
    [Documentation]     Test A-System and Function    GPIO
    #Initialize GPIO Environment
    GPIO Pin IO Verification


Case TNPT-222
    #Refer to IO_operation_on_multi_core_Stress_NG.robot
    [Tags]              Test A-System and Function    stress
    [Documentation]     StressNG for 12hrs
    StressNG Test

Case TNPT-176
    #Refer to GPU_Test.robot
    [Tags]              Test A-System and Function    stress
    [Documentation]     GPU Test Glmark2 for 12hrs
    GLMark2 Test

Case TNPT-196
    [Tags]              Test A-System and Function    stress
    [Documentation]     LAN Interface up / down stress test
    LAN Interface UP DOWN 500 times

Case TNPT-204
    [Tags]              Test A-System and Function    stress
    [Documentation]     USB device detect stress test
    Power ON_OFF And USB detection Test

# Case TNPT-735
#     [Tags]              Test A-System and Function    camera
#     [Documentation]     Camera Test-U-AR0234
#     Camera-TEVS-AR0234

Case TNPT-177 
    [Tags]              Test A-System and Function    stress  
    [Documentation]     WIFI Stress 12H
    Start WIFI stress    60

Case TNPT-167 
    [Tags]              Test A-System and Function    stress  
    [Documentation]     CPU_MEM_GPU_WIFI_Stresss
    Start CPU MEM GPU WIFI stress    60

Case TNPT-215
    [Tags]              Enhanced rate calculate    stress
    [Documentation]     Full_Device_Power_ON_OFF_Test (rev2)
    Full device ON OFF

Case TNPT-208
    [Tags]              Enhanced rate calculate    stress
    [Documentation]     SW reboot stress with full device test  (rev2)
    Full device reboot

Case TNPT-216
    [Tags]              Enhanced rate calculate    stress
    [Documentation]     Full_device Suspend Wake Up Test (rev2)
    Full device Suspend Wake Up Test

Case TUNT-200
    [Tags]              Test A-System and Function
    [Documentation]     CAN BUS - transmission
    #Check CAN Nodes
    Set CAN interface down
    Sleep    1
    CanbusFD Test


Case TNPT-88
    [Tags]              Test A-System and Function
    [Documentation]     Micro-SIM / Nano-SIM detection
    Check SIM Card

# Case TNPT-86
#     [Tags]              Test A-System and Function
#     [Documentation]     M.2 PCIE 4G LTE Module 
#     LTE Modem test with Ofono

Case TNUT-143
    [Tags]              Display-HDMI
    [Documentation]     Test A-System and Function    HDMI EDID
    Load Required Modules
    Parse HDMI EDID
    Resolution Check
    Generate Color Bar Image
    Display Color Bar Image

Case TNUT-145
    [Tags]              Display-HDMI
    [Documentation]     Test A-System and Function    HDMI LCD Display - Play Video & Glmark
    GPU Short Test Play
    VPU Short Test Clip Play

Case TNPT-870 
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - idle mode
    Power Consumption with Idle Mode

Case TNPT-871
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - Suspend Mode
    Power Consumption with Suspend Mode

Case TNPT-872
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - with CPU 100% Load 
    Power Consumption with CPU Load

Case TNPT-873
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]     Power Consumption Measurement - - with GPU Load
    Power Consumption with GPU running

Case TNPT-689
    [Tags]              Test D-Miscellanous Functional Test 
    [Documentation]      Check VizionSDK & VizionViewer tools
    Check VizionViewer SDK packages

Case TNUT-33
    #Refer to wifi_Connection_test.robot
    [Tags]              robot:skip    WLANFeature
    [Documentation]     Test A-System and Function    WIFI AP mode configuration with connmanctl
    Wifi Tether Mode Activate
    sleep    3
    Wifi Client Connect Test
    sleep   5
    Tester Wifi Connection Setting Purge
    Wifi Tether Mode Deactivate



Case TNPT-UVC VIZIONCAM
    [Tags]              Test A-System and Function    Camera 
    [Documentation]     UVC Camera Functionality Test
    UVC Cam Test
    UVC Vizion Control Test

Case TNUT-51
    [Tags]              Test A-System and Function    WWAN
    [Documentation]     Micro-SIM / Nano-SIM detection
    Check SIM Card 

Case TNUT-50
    [Tags]              Test A-System and Function    WWAN
    [Documentation]     M.2 PCIE 4G/5G LTE Module 
    LTE Modem test with ModemManager

Case TNUT-103
    #Refer to PWM_Test.robot
    [Tags]              Test A-System and Function    PWM    
    [Documentation]     PWM
    Enable PWM Folders

Case TNUT-67 and TNUT-68
    [Tags]              Test A-System and Function    Display   
    [Documentation]     LVDS Panel - Play Video & Glmark
    GPU Short Test Play
    VPU Short Test Clip Play

Case TNUT-71 and TNUT-72
    [Tags]              Test A-System and Function    Display    
    [Documentation]     LVDS Panel - Color Display and Resolutions
    Generate Color Bar Image
    Display Color Bar Image
    Resolution Check

Case TNUT-73
    [Tags]              Test A-System and Function    Display    
    [Documentation]     LVDS Panel - backlight and Touch interface check
    Backlight Control Check
    # the I2C Touch interface and USB Touch interface could not connect at the same time
    # so we need to run them separately or alternatively
    #I2C Touch interface Check
    USB Touch interface Check

Case TNUT-431
    [Tags]              Test A-System and Function    Peripheral
    [Documentation]     M.2 PCIE WIFI Module
    M.2 BT Device Scan Test
    M.2 WiFi Device Detection
    M.2 WiFi MAC Check
    M.2 WiFi Connection Test    TECHNEXION-RDTEST-5G
    M.2 WiFi Iperf3 Tx Test
    M.2 WiFi Connection Configuration Purge    TECHNEXION-RDTEST-5G

Case TNUT-532
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    Wi-Fi Connectivity - WiFi Connection with WPA3 Encryption
    #Connect to 5G AP - TECHNEXION-RDTEST-5G-WPA3-WPA3
    Wait Until Keyword Succeeds    3x    3    Wifi Connection test    TECHNEXION-RDTEST-5G-WIFI6-WPA3

Case TNUT-43 and TNUT-44
    [Tags]              Wireless
    [Documentation]     Test A-System and Function    Wifi Connectiviy - 11n / 11g (2.4G - BW 20Mhz/40Mhz) and Channel Test
    #Connect to 2.4 AP - TECHNEXION-RDTEST
    Wait Until Keyword Succeeds    3x    3    Wifi Connection test    TECHNEXION-RDTEST
Case TNUT-22 And Case TNUT-23
    [Tags]              Audio Codec
    [Documentation]     Test A-System and Function    Speaker headers
    ...                 Share the same test case TNPT34, use the speaker for test
    Audio Jack Test




Case TNUT-94
    [Tags]              System
    [Documentation]     Test A-System and Function    Software reboot
    Send Reboot command then Check Reboot State And Relogin


Case TNUT-911
    [Tags]              Test A-System and Function    Integration
    [Documentation]     CPU setting for Cores and Frequency and governor
    CPU_Setting_Integration_Test
    Print CPU Test Result HTML Table



