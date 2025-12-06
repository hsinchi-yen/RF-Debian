=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : TNUT-143, 145, 146
 Category          : Display 
 Script name       : Display_test.robot
 Author            : Lance
 Date created      : 2025-05-29
=========================================================================
Test purpose and tweak test scenario to fit in debian system:
- Perform glmark2-es2-wayland benchmark test
- To verify the HDMI display function
- To verify the HDMI EDID content
- To verify the current resolution for display include hdmi, lvds, mipi and ttl
- To verify the color bar test for display include hdmi, lvds, mipi and ttl

add test keywords for panel test and fit in debian system
Cover test cases:    TNUT-66, 67, 68, 69, 70, 71, 72, 73, 74, 75
# - To verify the VPU and GPU function
# - To verify i2c and usb touch functions
# - To verify the color bar test for display
# - To verify the backlight control for display
# - to verify the panel state after suspend/resume
update: date 2025-06-19
author: Lance
-------------------------------------------------------------------------

*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot

*** Variables ***
#most of the variables are defined in Common_Params.robot
${GPU_TEST_CMD}        glmark2-es2-wayland --fullscreen --annotate

${HDMI_KEY_KEYWORD}    DesignWare HDMI
@{EDID CONTAINER}      Identifier    
...    ModelName    
...    VendorName

#define the color patterns for color bar test
@{Color_patterns}=     red    green    blue    white    black    gradient
#Deprecated variables for color bar test, it is not used in debian system
# # dictionary (dict) for color bar test   
# &{COLOR_BAR}    red=sudo fb-test -r
# ...    green=sudo fb-test -g    
# ...    blue=sudo fb-test -b  
# ...    white=sudo fb-test -w  
# ...    black=sudo sh -c 'cat /dev/zero > /dev/fb0'
# ...    Fullcolor=sudo fb-test 

#Download Server IP for vpu test
${DL_SERVER_IP}         10.88.88.229
${TEST_CLIP_FILE}       big_buck_bunny_1080p_H264_AAC_25fps_7200K.mp4

#Resolution sets for display test
@{RESOLUTION_SET}=     3840x2160    1920x1080    1280x800    1368x768    720x1280    1280x720    800x480

#lvds backlight configuration
${LVDS_BACKLIGHT_PATH}    /sys/devices/platform/lvds_backlight/backlight/lvds_backlight/brightness

#touch i2c keyword
${I2C_TOUCH_KEYWORD}    EETI EXC80H60
# For 10 inch : eGalax Inc. eGalaxTouch P80H46
# For 15 inch : eGalax Inc. eGalaxTouch P80H60
# For 21.5 inch : eGalax Inc. eGalaxTouch P81X84
@{USB_TOUCH_KEYWORD}    eGalax Inc. eGalaxTouch P80H46    eGalax Inc. eGalaxTouch P80H60    eGalax Inc. eGalaxTouch P81X84


*** Keywords ***
#Deprecated Keywords for 3D glmark benchmark test, use the keywords in the GPU_Test.robot instead.
# 3D Glmark Benchmark Test
#     SerialLibrary.Write Data    ${GPU_TEST_CMD}${\n}
#     Sleep    6m 30s
#     ${3dbenchmark_log}=        SerialLibrary.Read All Data    UTF-8
#     Log    ${3dbenchmark_log}
#     ${3D_Score}=    Extract Glmark2 Score    ${3dbenchmark_log}
#     Should Contain    ${3dbenchmark_log}    glmark2 Score:
#     Log    GPU Benchmark Score : ${3D_Score}
    
# Extract Glmark2 Score
#     [Arguments]    ${glmark_log}
#     @{lines}=    Split To Lines    ${glmark_log}
#     ${score_line}=      Get From List    ${lines}    -3
#     Log    score line:${score_line}
 
#     ${score_entity}=       Get Regexp Matches    ${score_line}            \\d{2,}
#     ${return_score}=       Convert To String     ${score_entity}

#     RETURN    ${return_score}

Find HDMI I2C Bus
    SerialLibrary.Write Data    i2cdetect -l${\n}
    Sleep    1
    ${i2clog}=    SerialLibrary.Read All Data    UTF-8
    Log    ${i2clog}
    # Find the HDMI I2C bus number and adjust the regex pattern as needed for the debian system
    ${matches}=    Get Regexp Matches    ${i2clog}    i2c-(\\d)\\s+unknown\\s+${HDMI_KEY_KEYWORD}
    ${i2c_hdmi}=   Get Regexp Matches    ${matches[0]}    (\\d)
    ${i2c_id}=    Get From List    ${i2c_hdmi}    1   
    Log    HDMIID: ${i2c_id}    console=${DEBUG_LOG}
    RETURN    ${i2c_id}

EDID Content Check
    [Arguments]    ${edid_datalog}
    FOR    ${content}    IN    @{EDID CONTAINER}
        Run Keyword And Continue On Failure    Should Contain    ${edid_datalog}    ${content}
    END

Parse HDMI EDID
    ${i2c_bus}=    Find HDMI I2C Bus
    #modify the command to parse edid for debian system
    SerialLibrary.Write Data    sudo get-edid -b ${i2c_bus} | parse-edid${\n}
    ${hdmi_edid_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${hdmi_edid_log}    console=${DEBUG_LOG}
    EDID Content Check    ${hdmi_edid_log}

#Deprecated Keywords for color bar test, it is not used in debian system
# Stop the weston service
#     SerialLibrary.Write Data    systemctl stop weston${\n}
#     Sleep    1
#     ${stoplog}=    SerialLibrary.Read All Data    UTF-8
#     Log    ${stoplog}    console=${DEBUG_LOG}

#Deprecated Keywords for color bar test, it is not used in debian system
# Start the weston service
#     SerialLibrary.Write Data    systemctl start weston${\n}
#     Sleep    1
#     ${startlog}=    SerialLibrary.Read All Data    UTF-8
#     Log    ${startlog}    console=${DEBUG_LOG}

#Deprecated Keywords for color bar test, it is not used in debian system
# Color Bar Test
#     FOR    ${color}    IN    @{COLOR_BAR}
#         SerialLibrary.Write Data    ${COLOR_BAR}[${color}]${\n}
#         Sleep    3
#         ${colorlog}=    SerialLibrary.Read All Data    UTF-8
#         Log    Test Color:${color}, ${colorlog}    console=${DEBUG_LOG}
#     END


Download Short Video Clip for Display Test
    SerialLibrary.Write Data    ifconfig -a | grep -E "end|mlan|wlan" -A 2${\n}
    Sleep    1
    ${chklog}=    SerialLibrary.Read All Data    UTF-8
    Log    ${chklog}

    ${conn_stat}=    Run Keyword And Return Status    Should Match Regexp    ${chklog}    inet\ \\w+.\\w+.\\w+.\\w+

    IF    ${conn_stat} == $True

        #check if the test clip file is already downloaded
        SerialLibrary.Write Data    ls ${TEST_CLIP_FILE}${\n}
        Sleep    1
        ${file_check_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${file_check_log}    console=${DEBUG_LOG}
        ${file_exists}=    Run Keyword And Return Status    Should Contain    ${file_check_log}    ${TEST_CLIP_FILE}
        
        #if the file is not downloaded, download it
        IF    ${file_exists} == ${False}
              Log    Downloading the test clip file: ${TEST_CLIP_FILE}    
              SerialLibrary.Write Data    wget -O ${TEST_CLIP_FILE} http://${DL_SERVER_IP}/Videos/${TEST_CLIP_FILE}${\n}
              ${clip_dl_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
              Log    ${clip_dl_log} 
        ELSE
              Log    The test clip file ${TEST_CLIP_FILE} is already downloaded
        END
            
    ELSE    
        Log    Internal LAN/WLAN Connection is ${conn_stat}
        Fail
    END

VPU Short Test Clip Play
    Download Short Video Clip for Display Test
    #SerialLibrary.Write Data    timeout 15 gst-play-1.0 ${TEST_CLIP_FILE}${\n}
    # Play the video clip using totem for debian system
    #SerialLibrary.Write Data    totem --fullscreen ${TEST_CLIP_FILE} &${\n}
    SerialLibrary.Write Data    gst-launch-1.0 uridecodebin uri=file://$(pwd)/${TEST_CLIP_FILE} name=decoder decoder. ! queue ! audioconvert ! audioresample ! pulsesink decoder. ! imxvideoconvert_g2d ! waylandsink &${\n}
    Sleep   10
    SerialLibrary.Write Data    sudo pkill gst-launch-1.0 ${\n}
    Sleep    2
    SerialLibrary.Write Data    ${\n}
    Sleep    0.5
    SerialLibrary.Write Data    ${\n}
    Sleep    0.5
    ${clip_play_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${clip_play_log}    console=${DEBUG_LOG}
    Run Keyword And Continue On Failure    Should Contain    ${clip_play_log}    Terminated   

GPU Short Test Play
    SerialLibrary.Write Data    timeout 10 ${GPU_TEST_CMD}${\n}
    ${gpu_play_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${gpu_play_log}    console=${DEBUG_LOG}
    Run Keyword And Continue On Failure    Should Contain    ${gpu_play_log}    glmark2 Score:

#This keyword is used to load required modules - imagemagick for display test
Load Required Modules
    #check if read-edid is installed
    SerialLibrary.Write Data    dpkg -l | grep -iE read-edid${\n}
    Sleep    1
    ${check_module_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${check_module_log}    console=${DEBUG_LOG}
    ${read_edid_installed}=    Run Keyword And Return Status    Should Contain    ${check_module_log}    hardware information-gathering tool for VESA PnP monitors
    #if read-edid is not installed, install it
    IF    ${read_edid_installed} == ${False}
        SerialLibrary.Write Data    sudo apt-get install -y read-edid${\n}
        ${load_module_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${load_module_log}    console=${DEBUG_LOG}
        Run Keyword And Continue On Failure    Should Contain    ${load_module_log}    Setting up read-edid
    ELSE
        Log    Read-EDID is already installed
    END

    #check if imagemagick is installed
    SerialLibrary.Write Data    dpkg -l | grep -iE imagemagick${\n}
    Sleep    1
    ${check_module_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${check_module_log}    console=${DEBUG_LOG}
    ${image_magick_installed}=    Run Keyword And Return Status    Should Contain    ${check_module_log}    image manipulation programs -- binaries

    #if imagemagick is not installed, install it
    IF    ${image_magick_installed} == ${False}
        SerialLibrary.Write Data    sudo apt-get install -y imagemagick${\n}
        ${load_module_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${load_module_log}    console=${DEBUG_LOG}
        Run Keyword And Continue On Failure    Should Contain    ${load_module_log}    Setting up imagemagick
    ELSE
        Log    ImageMagick is already installed
    END
  
  
  #This keyword is used to generate color bar image for display test
Generate Color Bar Image
    Check if ImageMagick is installed
    #loop through the color patterns and generate color bar image
    FOR    ${color}    IN    @{Color_patterns}
        #set the gradient color bar image when the color is 'gradient'
        IF    '${color}' == 'gradient'
            SerialLibrary.Write Data    convert -size 1920x1080 gradient:red-blue ./Pictures/color_bar_${color}.png${\n}
        ELSE
            SerialLibrary.Write Data    convert -size 1920x1080 xc:${color} ./Pictures/color_bar_${color}.png${\n}
            Sleep    1
            ${gen_color_bar_log}=    SerialLibrary.Read All Data    UTF-8
            Log    ${gen_color_bar_log}    console=${DEBUG_LOG}
        END
    END

#This keyword is used to display color bar image for display test with Eye of Gnome
Display Color Bar Image
    #loop through the color patterns and display color bar image
    FOR    ${color}    IN    @{Color_patterns}
        SerialLibrary.Write Data    eog -nf ./Pictures/color_bar_${color}.png& ${\n}
        Sleep    3
        ${display_color_bar_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${display_color_bar_log}    console=${DEBUG_LOG}
    END
    #close the Eye of Gnome application
    SerialLibrary.Write Data    pkill eog${\n}
    Sleep    1
    ${close_color_bar_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${close_color_bar_log}    console=${DEBUG_LOG}˙

Resolution Check
    #check the current resolution for the panel
    SerialLibrary.Write Data    sudo fbset -s${\n}
    Sleep    1
    ${panel_res_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${panel_res_log}    console=${DEBUG_LOG}

    ${cur_res}=    Get Regexp Matches    ${panel_res_log}    geometry\\s(\\d+\\s\\d+)\\s
    ${is_cur_res_valid}=    Run Keyword And Return Status    Should Not Be Empty    ${cur_res}
    

    #check if the resolution is correct or being set
    IF    ${is_cur_res_valid}
        ${cur_res}=    Get Regexp Matches   ${panel_res_log}    mode\\s\"(\\d+x\\d+)\"
        Log    ${cur_res}    console=${DEBUG_LOG}
        Log    Resolution is set
    ELSE
        Fail    Fail to get current resolution
    END

    #check if the resolution is correct or being set
    ${panel_res}=    Get Regexp Matches    ${panel_res_log}    mode\\s\"(\\d+x\\d+)\"
    Log    Panel Resolution: ${panel_res}   console=${DEBUG_LOG}
    Should Contain Any    ${panel_res_log}    @{RESOLUTION_SET}

Backlight Control Check
    #check the current backlight brightness
    SerialLibrary.Write Data    sudo sh -c 'cat ${LVDS_BACKLIGHT_PATH}'${\n}
    Sleep    1
    ${backlight_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${backlight_log}    console=${DEBUG_LOG}
    ${org_backlight_value}=    Get Regexp Matches    ${backlight_log}    \\b(\\d+)\\b
    ${org_backlight_value}=    Convert To String    ${org_backlight_value[0]}
    Log    Current Backlight Brightness: ${org_backlight_value}    console=${DEBUG_LOG}

    #set the backlight brightness to from 0 to 7
    FOR    ${i}    IN RANGE    0    8
        SerialLibrary.Write Data    sudo sh -c 'echo ${i} > ${LVDS_BACKLIGHT_PATH}'${\n}
        Sleep    1
        ${set_backlight_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${set_backlight_log}    console=${DEBUG_LOG}
        #check if the backlight brightness is set correctly
        SerialLibrary.Write Data    sudo sh -c 'cat ${LVDS_BACKLIGHT_PATH}'${\n}
        Sleep    1
        ${check_backlight_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${check_backlight_log}    console=${DEBUG_LOG}
        ${check_backlight_value}=    Get Regexp Matches    ${check_backlight_log}    \\b(\\d+)\\b
        Log    Current Check Backlight Brightness: ${check_backlight_value}    console=${DEBUG_LOG}
        ${check_backlight_value}=    Convert To Number    ${check_backlight_value[0]}
        Should Be Equal    ${check_backlight_value}    ${i}    console=${DEBUG_LOG}
    END

    #set the backlight brightness to original value
    SerialLibrary.Write Data    sudo sh -c 'echo ${org_backlight_value} > ${LVDS_BACKLIGHT_PATH}'${\n}
    Sleep    1
    ${reset_backlight_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${reset_backlight_log}    console=${DEBUG_LOG}

I2C Touch interface Check
    #check if the i2c touch interface is available
    SerialLibrary.Write Data    sudo evtest${\n}
    Sleep    2
    ${i2c_touch_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${i2c_touch_log}    console=${DEBUG_LOG}
    
    #check if the i2c touch interface is available in the evtest log
    ${i2c_touch_stat}=    Run Keyword And Return Status    Should Contain    ${i2c_touch_log}    ${I2C_TOUCH_KEYWORD}
    IF    ${i2c_touch_stat} == ${True}
        Log    I2C Touch interface - ${I2C_TOUCH_KEYWORD} is available
    ELSE
        Log    I2C Touch interface - ${I2C_TOUCH_KEYWORD} is not available
        Fail   I2C Touch interface is not available
    END
    #quit the evtest application
    SerialLibrary.Write Data    ${CTRL_C}

USB Touch interface Check
    #check if the usb touch interface is available
    SerialLibrary.Write Data    sudo evtest${\n}
    Sleep    1
    ${usb_touch_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${usb_touch_log}    console=${DEBUG_LOG}

    #check if the usb touch interface is available in the evtest log
    ${usb_touch_stat}=    Run Keyword And Return Status    Should Contain Any    ${usb_touch_log}    @{USB_TOUCH_KEYWORD}
    IF    ${usb_touch_stat} == ${True}
        #if the usb touch interface is present, use regex to extract the keyword
        ${USB_TOUCH_KEYWORD}=    Get Regexp Matches    ${usb_touch_log}    (eGalax Inc. eGalaxTouch \\w+\\d+\\w+\\d+)
        ${USB_TOUCH_KEYWORD}=    Convert To String    ${USB_TOUCH_KEYWORD[0]}
        Log    USB Touch interface - ${USB_TOUCH_KEYWORD} is available
    ELSE
        Log    USB Touch interface - ${USB_TOUCH_KEYWORD} is not available
        Fail   USB Touch interface is not available
    END
    #quit the evtest application
    SerialLibrary.Write Data    ${CTRL_C}

Check if ImageMagick is installed
    SerialLibrary.Write Data    dpkg -l | grep -iE imagemagick${\n}
    Sleep    1
    ${check_module_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${check_module_log}    console=${DEBUG_LOG}
    ${image_magick_installed}=    Run Keyword And Return Status    Should Contain    ${check_module_log}    image manipulation programs -- binaries

    #if imagemagick is not installed, install it
    IF    ${image_magick_installed} == ${False}
        SerialLibrary.Write Data    sudo apt-get install -y imagemagick${\n}
        ${load_module_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${load_module_log}    console=${DEBUG_LOG}
        Run Keyword And Continue On Failure    Should Contain    ${load_module_log}    Setting up imagemagick
    ELSE
        Log    ImageMagick is already installed
    END