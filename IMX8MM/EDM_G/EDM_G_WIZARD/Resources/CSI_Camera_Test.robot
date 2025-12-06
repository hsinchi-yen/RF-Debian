=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT - For Tevs Camera test
 Category          : Peripherials - CSI1 Cameras 
 Script name       : CSI1_Camera_Test.robot
 Test Cases Converage : ALL TEVS Camera for CSI1 and CSI2
 TNPT-740,TNPT739,TNPT-738,TNPT-736,TNPT-735,TNPT-734,TNPT-733
 Author            : Lance
 Date created      : 20250214
=========================================================================

*** Settings ***
Library         String
Library         DateTime
Library         Collections
Resource        ../Resources/Common_Params.robot

*** Variables ***
#define CSI video interface
${CAM_PROBED_KEYWO}=    probe success

#${CSI_INF}=             CSI1
#${CSI_DEV}=           video0
#${CSI_ADDR}=          1-0048
#${MXC_ISI_ID}=          mxc_isi.0

##use regex to filter resolution
#${Resolution_temp}=    video/x-raw,${SPACE}*format=UYVY,.*\/1
${Resolution_temp}=    video/x-raw,${SPACE}*format=UYVY,${SPACE}width=\\d+,${SPACE}height=\\d+
@{err_msgs}=    Create List    ERROR    error    Error

#${CON_HOSTPC_IP}=    10.88.89.66

${STORAGE_PATH}=     ./Result
#change the nc port from 12345 to 99999 for prevent conflict with other test cases or in the host machine
${NC_PORT}=          99999

*** Keywords ***
# Check Cam Probe
#     [Arguments]    ${CSI_DEV}    ${CSI_ADDR}    ${MXC_ISI_ID}
#     SerialLibrary.Write Data     sudo dmesg | grep -iE "${CSI_DEV}|${CSI_ADDR}|${MXC_ISI_ID}"${\n}
#     #Sleep    1
#     ${dmesg_cam_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
#     Log    ${dmesg_cam_log}
#     ${cam_alive_state}=    Run Keyword And Return Status    Should Contain    ${dmesg_cam_log}    ${CAM_PROBED_KEYWO}
#     RETURN    ${cam_alive_state}

# Find Cam Nodes
#     [Arguments]    ${MXC_ISI_ID}
#     SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
#     SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
#     SerialLibrary.Write Data    sudo dmesg | grep -iE "${MXC_ISI_ID}.capture as" | tail -1${\n}
#     ${cam_nodes_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
#     ${cam_nodes}=    Get Regexp Matches    ${cam_nodes_msg}    video\\d+
#     Log    ${cam_nodes}[0]
#     RETURN    ${cam_nodes}[0]


Check Cam Probe
    [Arguments]     ${CSI_ADDR}    
    SerialLibrary.Write Data     sudo dmesg | grep -iE "${CSI_ADDR}"${\n}
    #Sleep    1
    ${dmesg_cam_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${dmesg_cam_log}
    ${cam_alive_state}=    Run Keyword And Return Status    Should Contain    ${dmesg_cam_log}    ${CAM_PROBED_KEYWO}
    RETURN    ${cam_alive_state}

Find Cam Nodes
    [Arguments]    ${CSI_ADDR}
    SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
    SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
    ${match_tevs}     ${_}=    Retrive Cam Infos    ${CSI_ADDR}
    ${match_tevs}=    Set Variable    ${match_tevs[0]}
    SerialLibrary.Write Data    sudo vizion-ctl -l | grep ${match_tevs}${\n}
    ${cam_nodes_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${cam_nodes}=    Get Regexp Matches    ${cam_nodes_msg}    video\\d+
    Log    ${cam_nodes}[0]
    RETURN    ${cam_nodes}[0]

Find Cam Index of Nodes
    [Arguments]    ${CSI_Node}
    SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
    SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
    SerialLibrary.Write Data    sudo vizion-ctl -l | grep ${CSI_Node}${\n}
    #Sleep    1
    ${CSI_Node_msg}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    #Log To Console   ${CSI_Node_msg}

    ${CSI_ID}=    Get Regexp Matches    ${CSI_Node_msg}    \\[\\d+\\]
    ${CSI_ID}=    Get Regexp Matches    ${CSI_ID}[0]    \\d+
    #og To Console   ${CSI_ID}[0]
    RETURN    ${CSI_ID}[0]
    
# Retrive Cam Infos
#     [Arguments]    ${CSI_DEV}    ${CSI_ADDR}    ${MXC_ISI_ID}
#     SerialLibrary.Write Data    sudo dmesg | grep -iE "${CSI_DEV}|${CSI_ADDR}|${MXC_ISI_ID}"${\n}
#     #Sleep    1
#     ${dmesg_cam_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
#     ${match_tevs}=        Get Regexp Matches    ${dmesg_cam_log}    TEVS-AR\\d+
#     ${match_Version}=     Get Regexp Matches    ${dmesg_cam_log}    Version:\\d+.\\d+.\\d.\\d

#     RETURN   ${match_tevs}    ${match_Version}
Retrive Cam Infos
    [Arguments]    ${CSI_ADDR}   
    SerialLibrary.Write Data    sudo dmesg | grep -iE "${CSI_ADDR}"${\n}
    #Sleep    1
    ${dmesg_cam_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${match_tevs}=        Get Regexp Matches    ${dmesg_cam_log}    TEVS-AR\\d+
    ${match_Version}=     Get Regexp Matches    ${dmesg_cam_log}    Version:\\d+.\\d+.\\d.\\d

    RETURN   ${match_tevs}    ${match_Version}
Show Cam all default resolution
    [Arguments]    ${CSI_DEV}
    #1st resolution set
    #gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{p=1} p; /device\.path = \/dev\/video0/{exit}'

    #2nd resolution set
    #gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{found++;} found==2, /\/dev\/video1/ {if ($0 ~ /Device found:/) found==0; else print}'
    #obtain the first camera device node
    #SerialLibrary.Write Data    vizion-ctl -l | head -1${\n} 
    #modified the 2025q2 release h
    SerialLibrary.Write Data    sudo vizion-ctl -l | head -2 | tail -1${\n}
    ${vzion_ctl_list}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    #Log To Console    ${CSI_DEV}
    ${1st_dev_node}=    Get Regexp Matches    ${vzion_ctl_list}    /dev/video\\d+
    ${1st_dev_node}=    Get Regexp Matches    ${1st_dev_node}[0]    video\\d+
    ${1st_dev_node}=    Set Variable    ${1st_dev_node}[0]
    

    IF    '${CSI_DEV}' == '${1st_dev_node}'
        #SerialLibrary.Write Data        gst-device-monitor-1.0 Video/Source:video/x-raw${\n}
        SerialLibrary.Write Data       gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{p=1} p; /device\\\.path = \\\/dev\\\/${CSI_DEV}/{exit}'${\n}
        ${cam_res_log}=    SerialLibrary.Read Until   ${Debian_TERMINATOR}
        Log    ${cam_res_log}
    ELSE
        SerialLibrary.Write Data        gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{found++;} found==2, /\\\/dev\\\/${CSI_DEV}/ \{if ($0 ~ /Device found:/) found==0; else print\}'${\n}
        ${cam_res_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${cam_res_log}
    END

    #SerialLibrary.Write Data        gst-device-monitor-1.0 Video/Source:video/x-raw${\n}
    #${cam_res_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${cam_res_log}

    #Extract resolution que
       ${match_res_set}=    Get Regexp Matches    ${cam_res_log}    ${Resolution_temp}
       Log    message: ${match_res_set}
       Log    message: ${Resolution_temp}
       ${match_res_set}=    Remove Format YUY2 From List    ${match_res_set}

    Log    ${match_res_set}
    RETURN    ${match_res_set}

Check Vizion Ctl 
    SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
    SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
    ${vizion_ctl_file}=    Set Variable    \/usr\/bin\/vizion-ctl
    SerialLibrary.Write Data    sudo find /usr | grep vizion-ctl${\n}
    #Sleep    5
    ${chk_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${chk_log}
    ${vizion_ctl_true}=    Run Keyword And Return Status    Should Contain    ${chk_log}    ${vizion_ctl_file}
    RETURN    ${vizion_ctl_true}

Network Connect checker
    #obtain IP address in console machine via self-build library EnvVariablesReturnLib.py
    ${CON_HOSTPC_IP}=    Ip4_Addr_Finder    ${CONSOLE_ETH_INF}
    SerialLibrary.Write Data    ping -c 3 ${CON_HOSTPC_IP}${\n}
    ${net_pinglog}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}  
    Log    ${net_pinglog}
    ${isconn}=    Run Keyword And Return Status    Should Not Contain     ${net_pinglog}    ${ERR_MESSAGE}
    
    IF    ${isconn} == ${False}

        #SerialLibrary.Write Data    sudo ifconfig ${ETH_INF} up${\n}
        SerialLibrary.Write Data    sudo nmcli device up ${ETH_INF}${\n}
        Sleep    0.5
        #SerialLibrary.Write Data    sudo ifconfig ${WIFI_INF} up${\n}
        SerialLibrary.Write Data    sudo nmcli device up ${WIFI_INF}${\n}
        Sleep    0.5
        #SerialLibrary.Write Data    systemctl restart connman${\n}
        #${conn_op_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Sleep    3
        #Log    ${conn_op_log}    console=${DEBUG_LOG}
        SerialLibrary.Write Data    ping -c 3 ${CON_HOSTPC_IP}${\n}
        ${net_pinglog}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}  
        Log    ${net_pinglog}
        ${isconn}=    Run Keyword And Return Status    Should Not Contain     ${net_pinglog}    ${ERR_MESSAGE}
    ELSE
        Log     ping OK: ${net_pinglog}
        RETURN    ${isconn}
    END

IP obtained checker
    ${ip_state}=    Set Variable    ${False}
    WHILE    not ${ip_state}
        SerialLibrary.Write Data    ifconfig -a | grep -iE "${ETH_INF}|${WIFI_INF}" -A 3${\n}
        #Sleep    1
        ${inet_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        ${ip_state}=    Run Keyword And Return Status    Should Match Regexp    ${inet_log}    inet 10\.88\.\\d+\.\\d+
        Log    ${inet_log}    console=${DEBUG_LOG}     
    END

CSI Cam Test
    [Arguments]    ${CSI_ADDR}    
    ${CSI_DEV}=    Find Cam Nodes    ${CSI_ADDR}

    ${iscamup}=    Check Cam Probe    ${CSI_ADDR}    
    ${net_stat}=    Network Connect checker
    IP obtained checker
    ${CON_HOSTPC_IP}=    Ip4_Addr_Finder    ${CONSOLE_ETH_INF}
    IF    ${iscamup} == ${True}
        ${cam_tevs_type}    ${cam_ver}    Retrive Cam Infos     ${CSI_ADDR}    
        ${cam_tevs_type}    ${cam_ver}    Set Variable    ${cam_tevs_type}[0]    ${cam_ver}[0]
        Log    Cam Type: ${cam_tevs_type}, Cam FW: ${cam_ver} 
        ${cam_test_res_set}=    Show Cam all default resolution    ${CSI_DEV}    
        #SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=${CSI_DEV} ! autovideosink${\n}
        FOR    ${test_res}    IN    @{cam_test_res_set}
            ${w_display}=    Get Regexp Matches    ${test_res}    width=\\d+
            ${h_display}=    Get Regexp Matches    ${test_res}    height=\\d+
            ${w_display}=    Set Variable   ${w_display}[0]   
            ${h_display}=    Set Variable   ${h_display}[0]   
            #Launch camera for test...
            #SerialLibrary.Write Data    timeout 5 gst-launch-1.0 v4l2src device=/dev/${CSI_DEV} ! ${test_res} ! waylandsink${\n}
            SerialLibrary.Write Data    timeout 5 gst-launch-1.0 v4l2src device=/dev/${CSI_DEV} ! textoverlay text="CAM: ${cam_tevs_type}, DEV:${w_display},${h_display}" valignment=top halignment=left ! ${test_res} ! imxvideoconvert_g2d ! waylandsink${\n}
            #Log To Console    gst-launch-1.0 v4l2src device=${CSI_DEV} ! ${test_res} ! waylandsink
            #Sleep    8
            ${cam_test_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Log    ${cam_test_log}    console=${DEBUG_LOG}
            
            Run Keyword And Continue On Failure    Should Not Contain Any   ${cam_test_log}    @{err_msgs}
            Sleep    0.5
            #Capture with Jpeg Test
            Log To Console    Resolution ${w_display} - ${h_display}: JPEG Capture Test...
            ${f_w}=    Get Regexp Matches    ${w_display}    \\d+
            ${f_h}=    Get Regexp Matches    ${h_display}    \\d+
            SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=/dev/${CSI_DEV} num-buffers=8 ! textoverlay text="CAM: ${cam_tevs_type}, SCR:${w_display},${h_display}" valignment=top halignment=left ! ${test_res} ! jpegenc snapshot=true ! filesink location=${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg${\n}
            SerialLibrary.Read Until    ${Debian_TERMINATOR}
            SerialLibrary.Write Data    sync${\n}
            ${cam_cap_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}

            
            #Transfer capture file to PC - initial the listening process in pc

            #Start Process    nc -l -p ${NC_PORT} > ${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg&
            #Start Process    nc -l -p ${NC_PORT} > ${CSI_INF}_${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg
            Start Process    bash    -c    nc -l -p ${NC_PORT} > ${STORAGE_PATH}/${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg    alias=nc_listener
            #Transfer capture file from DUT
            
            SerialLibrary.Write Data    nc -q 2 ${CON_HOSTPC_IP} ${NC_PORT} < ${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg${\n}
            ${result}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Log    ${result}
            #${rc}    ${output}    Run And Return Rc And Output    nc -l -p ${NC_PORT} > ${STORAGE_PATH}/${CSI_INF}_${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg
            #Log    Return Code: ${rc}
            #Log    Output: ${output}
            Sleep    2
            Log            <img src="${cam_tevs_type}_${f_w}[0]x${f_h}[0].jpeg">        html=true
        END
        Sleep    1
    ELSE
        Fail    Camera: /dev/${CSI_DEV} Probe Fail.
    END

Vizion Control Test
    [Arguments]    ${CSI_ADDR}
    ${CSI_DEV}=    Find Cam Nodes    ${CSI_ADDR}
    #update for newer vizionsdk
    ${CSI_ID}=     Find Cam Index of Nodes    ${CSI_DEV}

    #vizion control parameter set 1
    #legacy vizion sdk test set
    # @{vizion_ctrl_info_cmd_que}    Create List    -D
    # ...    -n 
    # ...    -L 
    # ...    -u
    # ...    --isp-fw-version
    # ...    --tevs-fw-version
    # ...    --uvc--fw-version
    # ...    -v 
    #update for newer vizionsdk
    @{vizion_ctrl_info_cmd_que}    Create List    -i
    ...    -l
    ...    -hi
    ...    -go
    ...    -so 0
    ...    -so 1
    ...    -so 2
    ...    -ro 
    ...    --get-timestamp
    ...    --reset-timestamp
    ...    --get-framecount
    ...    --reset-framecount
    ...    -g --all
    
    #vizion control exception parameter set 1
    @{vizionctl_cmd_err_msgs}    Create List    -i    --reset-timestamp    --reset-framecount    -g --all   
        

    @{vizion_ctrl_param_cmd_que}    Create List    brightness 
    ...    contrast
    ...    saturation
    ...    gamma
    ...    sharpness
    ...    backlight
    ...    noise
    ...    white_balance_mode
    ...    white_balance_temperature
    #...    jpeg_quality    only for UVC, i.MX8MM has no USB 3.0 port
    ...    exposure_mode
    ...    exposure_min_time
    ...    exposure_max_time
    ...    exposure_mode
    ...    exposure_time
    ...    exposure_gain
    ...    exposure_mode
    ...    flick_mode
    ...    special_effect
    ...    flip_mode
    ...    zoom_target
    ...    tilt_target
    ...    pan_target
    ...    throughput
    ...    max_fps
    ...    
    #vizion ctrl param exception set 
    @{vizionctl_param_err_msgs}    Create List    exposure_mode

    
    @{vizion_ctrl_param_verify_que}    Create List    2
    ...    20
    ...    20
    ...    20
    ...    10
    ...    50
    ...    10
    ...    0
    ...    15000
    #...    200    only for UVC, i.MX8MM has no USB 3.0 port
    ...    1
    ...    3333
    ...    133333
    ...    0
    ...    66666
    ...    10
    ...    2
    ...    3
    ...    4
    ...    3
    ...    20
    ...    3
    ...    7
    ...    250
    ...    33

    
    ${is_vizion_ctl}=    Check Vizion Ctl
    
    IF    ${is_vizion_ctl} == ${False}
        Fail    ${is_vizion_ctl} is not available
    ELSE
            #vizion-ctrl parameters Test set 1
            #update for newer vizionsdk
            ## Test commands with numeric parameters
            Log To Console    vizion-ctl: Test commands with numeric parameters
        FOR    ${param}    IN    @{vizion_ctrl_info_cmd_que}
            #launch command : vizion-ctl -d /dev/videoX ${params set 1}
            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} ${param}${\n}
            #update for newer vizionsdk
            SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
            SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} ${param}${\n}
            #Sleep    3
            ${vizion_ctl_test_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Log    ${vizion_ctl_test_log}    console=${DEBUG_LOG}

            #Log test output and check for error messages and exceptions
            IF    '${param}' in @{vizionctl_cmd_err_msgs}
                #Log    ${param} is an exception command
                Log    message: ${param} is an exception command, contain error message is fine
            ELSE
                #Log    ${param} is a normal command
                Log    message: ${param} is a normal command, should not contain error message
                Run Keyword And Continue On Failure    Should Not Contain Any    ${vizion_ctl_test_log}    @{err_msgs}
            END

        END

            #vizion-ctrl parameters Test set 2
            #update for newer vizionsdk
            ## Test commands with numeric parameters
            Log To Console    vizion-ctl: Set and Get verification
        FOR    ${param}    ${chk_val}    IN ZIP    ${vizion_ctrl_param_cmd_que}    ${vizion_ctrl_param_verify_que}    mode=SHORTEST
            #Log    ${param} : ${chk_val}    console=yes
            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} -s ${param}=${chk_val}${\n}
            #update for newer vizionsdk
            SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
            SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} -s ${param}=${chk_val}${\n}
            Sleep    0.5

            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} -g ${param}${\n}
            #update for newer vizionsdk
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} -g ${param}${\n}
            
            #Sleep    2
            #${vizion_ctl_test_log}=    SerialLibrary.Read All Data    UTF-8
            ${vizion_ctl_test_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
            Log    ${vizion_ctl_test_log}    console=${DEBUG_LOG}
            #Log test output and check for error messages and exceptions
            IF    '${param}' in @{vizionctl_param_err_msgs}
                #Log    ${param} is an exception command
                Log    Parameter: ${param} is an exception command, contain error message is fine
            ELSE
                #Log    ${param} is a normal command
                Log    Parameter: ${param} is a normal command, should not contain error message
                Run Keyword And Continue On Failure    Should Not Contain Any    ${vizion_ctl_test_log}    @{err_msgs}
            END 
        END 
        
    END

Remove Format YUY2 From List
    [Arguments]    ${input_list}
    ${output_list}=    Create List
    FOR    ${item}    IN    @{input_list}
        ${new_item}=    Replace String    ${item}    format=UYVY,    ""
        Append To List    ${output_list}    ${new_item}
    END
    RETURN    ${output_list}