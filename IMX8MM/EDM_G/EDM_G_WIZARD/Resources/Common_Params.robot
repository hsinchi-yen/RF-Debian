*** Settings ***
Library    SerialLibrary    encoding=UTF-8
Library    SSHLibrary

Library    String
Library    ../Libraries/EnvVariablesReturnLib.py
Library    ../Libraries/find_serial.py
Library    ../Libraries/FlashImageLibrary.py
Library    ../Libraries/Adfruit_FT232_GPIO.py
Library    ../Libraries/JenkinsImgLoad.py
# add All test operation robots script

Resource          ../Resources/Eth_Inf_Down_Up.robot
Resource          ../Resources/WatchDog_Test.robot
Resource          ../Resources/Console_Check.robot
Resource          ../Resources/SW_Reboot.robot
Resource          ../Resources/Gpio_Led_Test.robot
Resource          ../Resources/Bluetooth_Inf_Up_Down.robot
Resource          ../Resources/Wlan_Inf_Up_Down.robot
Resource          ../Resources/Uboot_Boot_Test.robot
Resource          ../Resources/Gpio_Pin_Mapping_check.robot
Resource          ../Resources/Mac_Id_Check.robot
Resource          ../Resources/Suspend_Resume_Eth_Check.robot
Resource          ../Resources/Eth_Ip_Ping.robot
Resource          ../Resources/Eth_Inf_Down_Up.robot
Resource          ../Resources/Eth_Speed_Change.robot
Resource          ../Resources/Eth_Iperf_test.robot
Resource          ../Resources/Spi_Device_Test.robot
Resource          ../Resources/I2c_Bus_Test.robot
Resource          ../Resources/Audio_Test.robot
Resource          ../Resources/Audio_Codec_Sample_Rate_Test.robot
Resource          ../Resources/Storage_RW_Test.robot
Resource          ../Resources/Wifi_Iperf_test.robot
Resource          ../Resources/Wifi_Connection_test.robot
Resource          ../Resources/Display_test.robot
Resource          ../Resources/Memory_test.robot
Resource          ../Resources/Power_Cycle_test.robot
Resource          ../Resources/Bluetooth_Test.robot
Resource          ../Resources/IO_operation_on_multi_core_Stress_NG.robot
Resource          ../Resources/GPU_Test.robot
Resource          ../Resources/LAN_Interface_Up_Down_Stress.robot
Resource          ../Resources/USB_device_detect_stress_Test.robot
Resource          ../Resources/TEVS-AR0234.robot
Resource          ../Resources/WIFI_Stress_12H.robot
Resource          ../Resources/SW_Reboot_audio_issue.robot
Resource          ../Resources/CPU_MEM_GPU_WIFI_Stress.robot
Resource          ../Resources/CPU_Benchmark.robot
Resource          ../Resources/Full_Device_Power_ON_OFF_Test_rev4.robot
Resource          ../Resources/SW_reboot_full_device_rev4.robot
Resource          ../Resources/Full_Device_Suspend_Wake_Up_Test_rev4.robot
Resource	      ../Resources/Flash_Image.robot
Resource          ../Resources/Memory_Benchmark.robot
Resource          ../Resources/BLE_throughput_test.robot
Resource          ../Resources/SystemInfo_Check_Test.robot
Resource          ../Resources/Video_Decode_Test.robot
Resource          ../Resources/Video_Encode_Test.robot
Resource          ../Resources/SSH_Conn_Test.robot
Resource          ../Resources/Can_Bus_Test.robot
Resource          ../Resources/CSI_Camera_Test.robot
Resource          ../Resources/LTE_Modem_Test.robot
Resource          ../Resources/GPP_PSU_Operation.robot
Resource          ../Resources/Pwr_Consumption_Meas.robot
Resource          ../Resources/Vizionviewer_SDK_Test.robot
Resource          ../Resources/Multiple_Panel_test.robot
Resource          ../Resources/PWM_Test.robot
Resource          ../Resources/VH40_Uart_Test.robot
Resource          ../Resources/Gpio_Control_Test.robot
Resource          ../Resources/LCD_Backlight_Test.robot
#Resource          ../Resources/OS_Image_Download.robot
Resource          ../Resources/OS_Image_Download_Via_SCP.robot
Resource          ../Resources/OS_Image_Download_From_Selenium.robot
Resource          ../Resources/Dump_Dmesg_Info.robot
Resource          ../Resources/CPU_Setting_Integration_Test.robot

*** Variables ***
# command share variables between DUT and Test PC
${TERMINATOR}    root@edm-g-imx8mm:~#
${Debian_TERMINATOR}    debian@edm-g-imx8mm:~$
${SERIAL_PORT}          /dev/ttyUSB0
${ETH_INF}    end0
${LOGIN_PROMPT}    edm-g-imx8mm login:
${LOGIN_ACC}    root
${Debian_ACC}    debian

#iw sdio - mlan , qca9377 - wlan
${WIFI_INF}    wlan0

#your test pc
${CONSOLE_ETH_INF}    ens33

#remote iperf server ip
${IPERF_SERV}    10.88.88.4

#power relay IP
${PWR_SW_IP}    10.88.88.163
${PWR_USERID}    root

#GPP-1326 control port
${GPP_CON}      /dev/ttyS0

${DEBUG_LOG}        no

#Test Images
# ${TEST_IMAGE_BMAP}        edm-g-imx8mm_debian12_wic.bmap
# ${TEST_IMAGE}             edm-g-imx8mm_debian12_wic.bz2

@{NXP_DEV_NAME}           Netchip Technology, Inc. Linux-USB File-backed Storage Gadget     
...    \NXP Semiconductors USB download gadget
*** Keywords ***
# Initial SERIAL PORT SET
#     ${SERIAL_PORT}=    find_serial_port
#     Set Global Variable    ${SERIAL_PORT}
Open Serial Port
    #${SERIAL_PORT}=    find_serial_port
    
    Add Port   ${SERIAL_PORT}
    ...        baudrate=115200
    ...        bytesize=8
    ...        parity=N
    ...        stopbits=1
    ...        timeout=60
    Reset Input Buffer     ${SERIAL_PORT}
    Reset Output Buffer    ${SERIAL_PORT}
    # SerialLibrary.Write Data    ${LOGIN_ACC}${\n}
    # ${loginlog}=    SerialLibrary.Read Until    ${TERMINATOR}
    Add Port   ${GPP_CON}
    ...        baudrate=115200
    ...        bytesize=8
    ...        parity=N
    ...        stopbits=1
    ...        timeout=60
    Reset Input Buffer     ${SERIAL_PORT}
    Reset Output Buffer    ${SERIAL_PORT}
Close Serial Port
    Delete All Ports

SSH Open Connection And Log In          
   SSHLibrary.Open Connection     ${PWR_SW_IP}
   SSHLibrary.Login               ${PWR_USERID}        

SSH Close All Connections
   SSHLibrary.Close Connection

#Remote Power Relay Board controller
Device ON
    [Documentation]    Device POWER ON
    SSHLibrary.Write    ./DOUT_CTRL.sh ON
    #SSHLibrary.Write    gpioset gpiochip2 7=1\n
    ${read_output}=     SSHLibrary.Read
    #Log to Console      ${read_output}
    Sleep    0.5

#Remote Power Relay Board controller
Device OFF
    [Documentation]    Device POWER OFF
    SSHLibrary.Write    ./DOUT_CTRL.sh OFF
    #SSHLibrary.Write    gpioset gpiochip2 7=0\n
    ${read_output}=     SSHLibrary.Read
    sleep     0.25
    #Log to Console      ${read_output}
    Sleep    0.5

# Use Serial Port
#     [Arguments]    ${port}
#     Log    Using serial port: ${port}


Initial Network Settings
    [Documentation]    Configure network settings based on tags
    [Arguments]    ${TEST_TAGS}
    IF    'Ethernet' in ${TEST_TAGS}
        Log    Configuring network settings for Ethernet test
        SerialLibrary.Write Data    sudo sh -c 'nmcli device up ${ETH_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    sudo sh -c 'nmcli device down ${WIFI_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${output}=    SerialLibrary.Read All Data    UTF-8
        Log    Network configuration output: ${output}
        Get Online Status
    ELSE IF    'Wireless' in ${TEST_TAGS}
        Log    Configuring network settings for Wireless test
        SerialLibrary.Write Data    sudo sh -c 'nmcli device down ${ETH_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    sudo sh -c 'nmcli device up ${WIFI_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${output}=    SerialLibrary.Read All Data    UTF-8
        Log    Network configuration output: ${output}

    ELSE IF    'WWAN' in ${TEST_TAGS}
        Log    Configuring network settings for WWAN test
        SerialLibrary.Write Data    sudo sh -c 'nmcli device down ${ETH_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    sudo sh -c 'nmcli device down ${WIFI_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${output}=    SerialLibrary.Read All Data    UTF-8
        Log    Network configuration output: ${output}
    ELSE 
        #SerialLibrary.Write Data    sudo sh -c 'ifconfig ${ETH_INF} up'${\n}
        SerialLibrary.Write Data    sudo sh -c 'nmcli device up ${ETH_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        #SerialLibrary.Write Data    sudo sh -c 'ifconfig ${WIFI_INF} up'${\n}
        SerialLibrary.Write Data    sudo sh -c 'nmcli device up ${WIFI_INF}'${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        #${output}=    SerialLibrary.Read All Data    UTF-8
        #Log    Network configuration output: ${output}
    END
    Sleep    1
    Reset Input Buffer
    Reset Output Buffer


Get Online Status
    [Documentation]    Get the online status of the device
    FOR    ${counter}    IN RANGE    1    11
        SerialLibrary.Write Data    sudo sh -c 'ifconfig -a | grep -iE "end[0-9]|eth[0-9]|wlan[0-9]|mlan[0-9]" -A 3'${\n}
        Sleep    3
        ${ifup_log}=    SerialLibrary.Read All Data    UTF-8
        Log    Network status: ${ifup_log}
        ${on_status}=   Run Keyword And Return Status    Should Match Regexp    ${ifup_log}    inet 10.88.\\w+.\\w+
        IF    ${on_status} == ${True}
            #Log    Device is online
            Exit For Loop
        END
    END
    Should Be True    ${on_status}    Device is offline


Change Console Log Level
    [Documentation]    Change the console log level to 7 for newer kernels 6.6
    SerialLibrary.Write Data    sudo sh -c 'echo "7 4 1 7" > /proc/sys/kernel/printk'${\n}
    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    SerialLibrary.Write Data    sudo sh -c 'cat /proc/sys/kernel/printk'${\n}
    #Sleep    1
    ${log_lv_dump$}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${log_lv_dump$}

Bracketed Paste Mode Check 
    [Documentation]    To set bracketed paste mode off 
    # The mode ON will affect the robot to get wrong list due to "[?2004l" ANSI escape sequence shown up 
    SerialLibrary.Write Data    bind -v | grep enable-bracketed-paste${\n}
    #Sleep    1
    #${result}=    SerialLibrary.Read All Data    UTF-8
    ${result}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    IF     'on' in $result
        #SerialLibrary.Write Data    bind 'set enable-bracketed-paste off'${\n}
        #permanently set to off
        SerialLibrary.Write Data    echo 'set enable-bracketed-paste off' >> ~/.inputrc && bind -f ~/.inputrc${\n}
        Sleep    0.5
        SerialLibrary.Write Data    bind -v | grep enable-bracketed-paste${\n}
        #Sleep    1
        #${result_dump$}=    SerialLibrary.Read All Data    UTF-8
        ${result_dump$}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Run Keyword And Continue On Failure    Should Contain    ${result_dump$}    off
        Log    Bracketed Paste Mode: OFF     console=${DEBUG_LOG}

    END

Debian Autologin
    [Documentation]    To set autologin with command set 
    ${daemon_path}=    set Variable    /etc/gdm3/daemon.conf

    # Original command uses single quotes to avoid shell escaping: 
    # sudo sed -i '/^\[daemon\]/a AutomaticLoginEnable=true' /etc/gdm3/daemon.conf
    # In Robot, we need double backslashes to escape the [ character
    
    ${autologing}=    Set Variable    sudo sed -i '/^\\[daemon\\]/a AutomaticLoginEnable=true' ${daemon_path}
    ${autologinuser}=    Set Variable    sudo sed -i '/^AutomaticLoginEnable=true/a AutomaticLogin=debian' ${daemon_path}
    
    # This command searches for the "[daemon]" pattern in the GDM3 daemon configuration file
    # and displays 4 lines after the match, excluding commented lines (lines starting with #)
     
    SerialLibrary.Write Data    grep -A4 "^\\[daemon\\]$" /etc/gdm3/daemon.conf | grep -v "^#"${\n}
    Sleep    0.5
    ${setting_check$}=    SerialLibrary.Read All Data    UTF-8
    #Log    ${setting_check$}
    ${isloginTrue}=    Run keyword and return status    Should Contain    ${setting_check$}    AutomaticLoginEnable=true
    ${isloginuserTrue}=    Run keyword and return status    Should Contain    ${setting_check$}    AutomaticLogin=debian
    # @{required}=    Create List    AutomaticLoginEnable=true    AutomaticLogin=debian
    # ${isautologin}=    Run keyword and return status    Should Contain Match    ${setting_check$}    @{required}

    IF    ${isloginTrue} == ${FALSE} and ${isloginuserTrue} == ${FALSE}
   
        Log    Autologin setting not enble...Start to set     level=WARN     console=${DEBUG_LOG}
        SerialLibrary.Write Data    ${autologing}${\n}
        Sleep    1
        SerialLibrary.Write Data    ${autologinuser}${\n}
        Sleep    1
        Send Reboot Command Then Check Reboot State And Relogin
        Sleep    5
        SerialLibrary.Write Data    grep -A4 "^\\[daemon\\]$" /etc/gdm3/daemon.conf | grep -v "^#"${\n}
        Sleep    0.5
        ${setting_check}=    SerialLibrary.Read All Data    UTF-8
        #Log    ${setting_check}
        Should Contain    ${setting_check}    AutomaticLoginEnable=true
        Should Contain    ${setting_check}    AutomaticLogin=debian
        Log    Autologin setting completed     console=${DEBUG_LOG}
    ELSE IF    ${isloginTrue} == ${True} and ${isloginuserTrue} == ${True}
    
        Log    Autologin already set         console=${DEBUG_LOG}

    END
   



Alsamixer init 
    [Documentation]    For redmine#1333, use alsamixer should init  
    [Arguments]    ${TEST TAGS}
    IF    'Audio Codec' or 'GPU' in $TEST_TAGS

        SerialLibrary.Write Data    sudo alsactl -U init${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Sleep    1

    END

Debian user Login     
    [Documentation]    For some cases like BT A2DP/GPU/VPU test needs debian user login  
    [Arguments]    ${TEST TAGS}
    
    IF    'RequiresDebianUser' in $TEST_TAGS
        ${DUT_IP}=    Get Eth Ip Address
        SerialLibrary.Write Data    ssh ${Debian_ACC}@${DUT_IP}${\n}
        Sleep    5
        ${debian_login_log}=    SerialLibrary.Read All Data    UTF-8    
        Log    ${debian_login_log}
        IF    "Are you sure you want to continue connecting (yes/no/[fingerprint])?" in $debian_login_log
            Log    Host key verification prompt detected. Sending 'yes'.     console=${DEBUG_LOG}
            SerialLibrary.Write Data    yes${\n}
            Sleep    1
            ${debian_login_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Run Keyword And Continue On Failure    Should Contain    ${debian_login_log}    ${Debian_TERMINATOR}

        ELSE IF     '${Debian_TERMINATOR}' in $debian_login_log
            Log    SSH login successful.     console=${DEBUG_LOG}
        ELSE 
            Log    Full output received before failure: ${debian_login_log}     console=${DEBUG_LOG}
            Fail    SSH login failed. Did not receive expected password prompt or debian shell prompt.
        END

    END
    Bracketed Paste Mode Check

    
Debian user Logout
    [Documentation]    Logs out of debian user session if RequiresDebianUser tag is present
    [Arguments]    ${TEST TAGS}
    IF    'RequiresDebianUser' in $TEST_TAGS
        Reset Input Buffer
        Reset Output Buffer
        SerialLibrary.Write Data    who${\n}
        Sleep    1   
        ${who_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR} 
        ${RE_PTSID}=       Get Regexp Matches    ${who_log}    pts/\\d
        ${PTSID}=    Get From List    ${RE_PTSID}       0
        SerialLibrary.Write Data    pkill -KILL -t ${PTSID}${\n}
        Sleep    1
        ${debian_logout_log}=    SerialLibrary.Read Until    ${TERMINATOR}
        Run Keyword And Continue On Failure    Should Contain    ${debian_logout_log}    closed
    END

SW Package Check
    [Arguments]    ${package_name}
    SerialLibrary.Write Data   dpkg -s ${package_name}${\n}  
    #Sleep    1
    #${check_log}=    SerialLibrary.Read All Data    UTF-8
    ${check_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    IF    'not installed' in $check_log
        Log    Waiting for installation process as ${package_name} is not installed     level=WARN     console=${DEBUG_LOG}
        SerialLibrary.Write Data   sudo apt install -y ${package_name}${\n}
        ${install_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${install_log}
        IF    'Unable to locate package' in $install_log
            Fail    Package install got problems , please check !
        END
    ELSE IF    'Status: install ok' in $check_log
        Log    ${package_name} installed already
    END  


Initialize prompt Setup
    [Documentation]    Initialize the console prompt and environment variables
    [Arguments]    ${TEST_TAGS}

    IF  'LoadImage' in ${TEST_TAGS}
        #do nothing
        Log    LoadImage test, skipping prompt setup
    ELSE
         Run Keywords     SSH Open Connection And Log In 
        #...    AND    Open Serial Port
        ...    AND    Abort Previous Operations   
        #...    AND    Debian Autologin  #For Debian
        ...    AND    Bracketed Paste Mode Check  #For Debian
        ...    AND    Initial Network Settings    ${TEST TAGS}
        ...    AND    Change Console Log Level
        ...    AND    Alsamixer init    ${TEST TAGS}     #For Debian
        ...    AND    Debian user Login  ${TEST TAGS}    #For Debian
    END

Abort Previous Operations 
    SerialLibrary.Write Data    ${CTRL_C}
    Reset Input Buffer     ${SERIAL_PORT}
    Reset Output Buffer    ${SERIAL_PORT}
    SerialLibrary.Write Data    cd ~/${\n}
    Sleep    0.1
    SerialLibrary.Write Data    ${\n}
    Sleep    0.1
    ${apo_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${apo_log}