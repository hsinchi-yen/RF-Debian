=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT - For TN UVCI Camera test
 Category          : Peripherials - UVC Cameras 
 Script name       : UVC_Camera_Test.robot
 Test Cases Converage : TN UVC Camera for USB portrs
 TNPT-704,705,706,707,708,710
 Author            : Lance
 Date created      : 20250415

Limtation         : it's only for Single TN UVCI camera test,
...    the legacy camera UVCI OV5640 is not supported
=========================================================================

*** Settings ***
Library         String
Library         DateTime
Library         Collections
Resource        ../Resources/Common_Params.robot

*** Variables ***
#define CSI video interface
${UVCCAM_PROBED_KEYWO}=    TechNexion VCI-

##use regex to filter resolution
#${Resolution_temp}=    video/x-raw,${SPACE}*format=YUY2,.*\/1
${UVC_Resolution_temp}=     video/x-raw,${SPACE}*format=UYVY,${SPACE}*width=\\d+,${SPACE}*height=\\d+

@{err_msgs}=    Create List    ERROR    error

${CON_HOSTPC_IP}=    10.88.89.66
${STORAGE_PATH}=     ./Result
${NC_PORT}=          99999

*** Keywords ***
Check USB Cam Probe
    SerialLibrary.Write Data    lsusb | grep -iE "vci-"${\n}
    Sleep    1
    ${dmesg_cam_log}=    SerialLibrary.Read All Data
    Log    ${dmesg_cam_log}
    ${cam_alive_state}=    Run Keyword And Return Status    Should Contain    ${dmesg_cam_log}    ${UVCCAM_PROBED_KEYWO}
    RETURN    ${cam_alive_state}

Find UVC Cam Node
    SerialLibrary.Write Data    sudo vizion-ctl -l | tail -1${\n}
    Sleep    1
    ${cam_nodes_msg}=    SerialLibrary.Read All Data
    Log    ${cam_nodes_msg}
    ${cam_nodes}=    Get Regexp Matches    ${cam_nodes_msg}    video\\d+
    Log    ${cam_nodes}[0]
    RETURN    ${cam_nodes}[0]

Find UVC Cam Index of Nodes
    [Arguments]    ${CSI_Node}
    SerialLibrary.Write Data    sudo vizion-ctl -l | grep ${CSI_Node}${\n}
    Sleep    1
    ${node_msg}=    SerialLibrary.Read All Data    UTF-8
    Log    ${node_msg}
    ${CSI_ID}=    Get Regexp Matches    ${node_msg}    Info:${SPACE}\\[\\d+\\]${SPACE}
    ${CSI_ID}=    Get Regexp Matches    ${CSI_ID}[0]    \\d+
    Log To Console   ${CSI_ID}[0]
    RETURN    ${CSI_ID}[0]
    
Retrive UVC Cam Infos
    SerialLibrary.Write Data    vizion-ctl -l${\n}
    Sleep    1
    ${dmesg_cam_log}=    SerialLibrary.Read All Data    
    ${match_uvcam}=        Get Regexp Matches    ${dmesg_cam_log}    VCI-AR\\d{4}
    RETURN    ${match_uvcam}[0]  

Show Cam all default resolution
    [Arguments]    ${UVC_DEV}
    #1st resolution set
    #gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{p=1} p; /device\.path = \/dev\/video0/{exit}'

    #2nd resolution set
    #gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{found++;} found==2, /\/dev\/video1/ {if ($0 ~ /Device found:/) found==0; else print}'
    #obtain the first camera device node
    #SerialLibrary.Write Data    vizion-ctl -l | head -1${\n} 
    #modified the 2025q2 release 
    SerialLibrary.Write Data    vizion-ctl -l | tail -1${\n}
    Sleep    1
    ${vzion_ctl_list}=    SerialLibrary.Read All Data    UTF-8
    Log To Console    ${UVC_DEV}
    
    #SerialLibrary.Write Data        gst-device-monitor-1.0 Video/Source:video/x-raw | awk '/Device found:/{found++;} found==3, /\\\/dev\\\/${UVC_DEV}/ \{if ($0 ~ /Device found:/) found==0; else print\}'${\n}
    SerialLibrary.Write Data         gst-device-monitor-1.0 Video/Source:video/x-raw 2>/dev/null | awk '/^Device found:/ {count++; printing=0} count==3 {printing=1} printing {print} printing && /gst-launch-1.0 v4l2src device=\\\/dev\\\/${UVC_DEV}/ {exit}'${\n}

    Sleep    3
    ${uvc_cam_res_log}=    SerialLibrary.Read All Data    UTF-8
    #${uvc_cam_res_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log     ${uvc_cam_res_log}

    #Extract resolution que
    ${match_res_set}=    Get Regexp Matches     ${uvc_cam_res_log}    ${UVC_Resolution_temp}
    Log    ${match_res_set}
    RETURN    ${match_res_set}

Check Vizion Ctl 
    SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
    SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
    ${vizion_ctl_file}=    Set Variable    \/usr\/bin\/vizion-ctl
    SerialLibrary.Write Data    sudo find /usr | grep vizion-ctl${\n}
    Sleep    5
    ${chk_log}=    SerialLibrary.Read All Data    UTF-8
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
        #SerialLibrary.Write Data    ifconfig ${ETH_INF} up${\n}
        SerialLibrary.Write Data    sudo nmcli device up ${ETH_INF}${\n}
        Sleep    0.5
        #SerialLibrary.Write Data    ifconfig ${WIFI_INF} up${\n}
        SerialLibrary.Write Data    sudo nmcli device up ${WIFI_INF}${\n}
        Sleep    0.5
        #SerialLibrary.Write Data    systemctl restart connman${\n}
        #${conn_op_log}=    SerialLibrary.Read Until    ${TERMINATOR}
        #Sleep    3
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
        Sleep    1
        ${inet_log}=    SerialLibrary.Read All Data    UTF-8
        ${ip_state}=    Run Keyword And Return Status    Should Match Regexp    ${inet_log}    inet 10\.88\.\\d+\.\\d+
        Log    ${inet_log}    console=${DEBUG_LOG}     
    END


UVC JPEG Capture 
    [Arguments]    ${UVC_DEV}    ${WIDTH}    ${HEIGHT}    ${cam_uvc_type}
    FOR    ${counter}    IN RANGE    1    4
        SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
        SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
        Log To Console   Attempt: ${counter}
        SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=/dev/${UVC_DEV} io-mode=2 num-buffers=4 ! image/jpeg, width=${WIDTH}, height=${HEIGHT} ! jpegdec ! videoconvert ! jpegenc ! filesink location=${cam_uvc_type}_${WIDTH}x${HEIGHT}.jpeg${\n}
        Sleep    4
        ${uvc_cap_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${uvc_cap_log}    

        SerialLibrary.Write Data    ls -l ${cam_uvc_type}_${WIDTH}x${HEIGHT}.jpeg | awk -F ' ' '{print $5}'${\n}
        Sleep    1
        ${uvc_cap_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${uvc_cap_log}

        ${log_lines}=    Split To Lines    ${uvc_cap_log}
        ${file_size}=    Get From List    ${log_lines}    -2
        ${file_size}=    Convert To Integer    ${file_size}
        ${file_stat}=    Run Keyword And Return Status    Should Not Be Equal As Integers    ${file_size}    0
        IF     ${file_stat} == ${False}
            Continue For Loop
        ELSE
            Exit For Loop
        END
    END

UVC Cam Test
    #check if the uvc camera is connected
    ${UVC_DEV}=    Find UVC Cam Node    
    ${iscamup}=    Check USB Cam Probe   

    ${net_stat}=    Network Connect checker
    #confirm the network connection
    IP obtained checker

    IF    ${iscamup} == ${True}
        ${cam_uvc_type}    Retrive UVC Cam Infos
        Log     Cam Type: ${cam_uvc_type}

        ${uvc_cam_test_res_set}=    Show Cam all default resolution    ${UVC_DEV}   
        #SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=${CSI_DEV} ! autovideosink${\n}
        FOR    ${test_res}    IN    @{uvc_cam_test_res_set}
            ${w_display}=    Get Regexp Matches    ${test_res}    width=\\d+
            ${h_display}=    Get Regexp Matches    ${test_res}    height=\\d+
            ${w_display}=    Set Variable   ${w_display}[0]   
            ${h_display}=    Set Variable   ${h_display}[0]   
            #Launch camera for test...
            #SerialLibrary.Write Data    timeout 5 gst-launch-1.0 v4l2src device=/dev/${CSI_DEV} ! ${test_res} ! waylandsink${\n}
            SerialLibrary.Write Data    timeout 5 gst-launch-1.0 v4l2src device=/dev/${UVC_DEV} io-mode=2 ! textoverlay text="CAM: ${cam_uvc_type}, DEV:UVC, ${w_display},${h_display}" valignment=top halignment=left ! ${test_res} ! videoconvert ! waylandsink${\n}
            #Log To Console    gst-launch-1.0 v4l2src device=${CSI_DEV} ! ${test_res} ! waylandsink
            Sleep    8
            ${cam_test_log}=    SerialLibrary.Read All Data    
            Log    ${cam_test_log}    console=${DEBUG_LOG}
            
            Run Keyword And Continue On Failure    Should Not Contain Any   ${cam_test_log}    @{err_msgs}
            Sleep    1
            #Capture with Jpeg Test
            Log To Console    JPEG Capture Test...
            ${f_w}=    Get Regexp Matches    ${w_display}    \\d+
            ${f_h}=    Get Regexp Matches    ${h_display}    \\d+
            #SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=/dev/${UVC_DEV} io-mode=2 num-buffers=10 ! textoverlay text="CAM: ${cam_uvc_type}, SCR:UVC, ${w_display},${h_display}" valignment=top halignment=left ! ${test_res} ! jpegenc snapshot=true ! filesink location=${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg${\n}
            #Sleep    1
            #use mjpegenc to capture the image
            
            #SerialLibrary.Write Data    gst-launch-1.0 v4l2src device=/dev/${UVC_DEV} io-mode=2 num-buffers=4 ! image/jpeg, width=${f_w}[0], height=${f_h}[0] ! jpegdec ! videoconvert ! jpegenc ! filesink location=${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg${\n}
            UVC JPEG Capture    ${UVC_DEV}    ${f_w}[0]    ${f_h}[0]    ${cam_uvc_type}   
            Start Process    bash    -c    nc -l -p ${NC_PORT} > ${STORAGE_PATH}/UVC_${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg

            SerialLibrary.Write Data    nc -q 2 ${CON_HOSTPC_IP} ${NC_PORT} < ${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg${\n}
            #${rc}    ${output}    Run And Return Rc And Output    nc -l -p ${NC_PORT} > ${STORAGE_PATH}/UVC_${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg
            #${output}    Run    nc -l -p ${NC_PORT} > ${STORAGE_PATH}/UVC_${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg
            #Log    Return Code: ${rc}
            #Log    Output: ${output}
            Sleep    2
            Log            <img src="UVC_${cam_uvc_type}_${f_w}[0]x${f_h}[0].jpeg">        html=true
        END
        Sleep    3
    ELSE
        Fail    Camera: /dev/${UVC_DEV} Probe Fail.
    END

UVC Vizion Control Test
    ${UVC_DEV}=    Find UVC Cam Node 
    #update for newer vizionsdk
    ${CSI_ID}=     Find UVC Cam Index of Nodes    ${UVC_DEV}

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
        

    @{vizion_ctrl_param_cmd_que}    Create List    brightness 
    ...    contrast
    ...    saturation
    ...    gamma
    ...    sharpness
    ...    backlight
    ...    noise
    ...    white_balance_mode
    ...    white_balance_temperature
    ...    jpeg_quality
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

    
    @{vizion_ctrl_param_verify_que}    Create List    2
    ...    20
    ...    20
    ...    20
    ...    10
    ...    50
    ...    10
    ...    0
    ...    15000
    ...    200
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
            SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
            SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
            Sleep    0.5
            #launch command : vizion-ctl -d /dev/videoX ${params set 1}
            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} ${param}${\n}
            #update for newer vizionsdk
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} ${param}${\n}
            Sleep    3
            ${vizion_ctl_test_log}=    SerialLibrary.Read All Data    UTF-8
            Log    ${vizion_ctl_test_log}    
            Run Keyword And Continue On Failure    Should Not Contain Any    ${vizion_ctl_test_log}    @{err_msgs}
        END

            #vizion-ctrl parameters Test set 2
            #update for newer vizionsdk
            ## Test commands with numeric parameters

            Log To Console    vizion-ctl: Set and Get verification
        FOR    ${param}    ${chk_val}    IN ZIP    ${vizion_ctrl_param_cmd_que}    ${vizion_ctrl_param_verify_que}
            SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
            SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}

            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} -s ${param}=${chk_val}${\n}
            #update for newer vizionsdk
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} -s ${param}=${chk_val}${\n}
            Sleep    1

            #SerialLibrary.Write Data    vizion-ctl -d /dev/${CSI_DEV} -g ${param}${\n}
            #update for newer vizionsdk
            SerialLibrary.Write Data    sudo vizion-ctl -d ${CSI_ID} -g ${param}${\n}
            
            Sleep    1
            ${vizion_ctl_test_log}=    SerialLibrary.Read All Data    UTF-8
            Log    ${vizion_ctl_test_log}    console=yes    
            Run Keyword And Continue On Failure    Should Not Contain Any    ${vizion_ctl_test_log}    @{err_msgs}
        END 
        
    END

