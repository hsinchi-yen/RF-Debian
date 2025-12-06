=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : TNPT-66/73/74/75 (LVDS)
                     TNPT-520/522/525 (TTL)
 Category          : Function Test  
 Script name       : Multiple_Panel_test.robot
 Author            : Raymond 
 Date created      : 20240813
=========================================================================
*** Settings ***
Library        Collections
Resource          ../Resources/Common_Params.robot



*** Variables ***
@{COLORS}    r    g    b    w
@{FREQUENCIES}    2    0

${IMGFILES}    Img_Patterns.gz
${IMGPath}    ./Img_Patterns
*** Keywords ***
Download Image Pattern
    SerialLibrary.Write Data    ifconfig -a | grep -E "end|eth|mlan|wlan" -A 2${\n}
    Sleep    1
    ${chklog}=    SerialLibrary.Read All Data    UTF-8
    Log    ${chklog}

    ${conn_stat}=    Run Keyword And Return Status    Should Match Regexp    ${chklog}    inet\ \\w+.\\w+.\\w+.\\w+

    IF    ${conn_stat} == $True
          SerialLibrary.Write Data    wget http://${DL_SERVER_IP}/Img_Patterns/${IMGFILES}${\n}
          Sleep    1

          ${dl_log}=    SerialLibrary.Read Until    ${TERMINATOR}
          Log    ${dl_log} 
          Run Keyword And Continue On Failure    Should Contain    ${dl_log}    ‘${IMGFILES}’ saved
          SerialLibrary.Write Data     tar -vxf ${IMGFILES}${\n}
          Sleep    1
          SerialLibrary.Write Data     sync${\n}
          SerialLibrary.Write Data     rm ${IMGFILES}${\n}
          Sleep    1
          SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
          SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
    ELSE    
        Log    Internal LAN/WLAN Connection is ${conn_stat}
        Fail
    END
    
Img Patterns Test
    Log     \n Start Iamge Patterns testing...    console=${DEBUG_LOG}
    @{play_errs}=    Create List    ERROR     error     Error
    # To list up the image files and sorting number then create as list 
    SerialLibrary.Write Data    find ./Img_Patterns -type f | cut -d '/' -f3 | grep -v '^10_' | sort; find ./Img_Patterns -type f | cut -d '/' -f3 | grep '^10_'${\n}
    Sleep    1
    ${output}=      SerialLibrary.Read All Data    UTF-8  
    @{file_list}=    Split To Lines    ${output}
    ${file_list}=    Get Slice From List    ${file_list}    2
    ${file_list}=    Get Slice From List    ${file_list}    end=-1

   
    ${filtered_list}=    Create List
    FOR    ${item}    IN    @{file_list}
        ${item}=    Strip String    ${item}
        Run Keyword If    '${item}' != ''    Append To List    ${filtered_list}    ${item}
    END
    Log List    ${filtered_list}


    FOR    ${img}    IN    @{filtered_list}
        #Use Fetch From Right keyword to read the extension file name
        ${ext}=    Fetch From Right    ${img}    .
        Run Keyword If    '${ext}' == 'jpg'    Set Test Variable    ${decoder}    jpegdec
        Run Keyword If    '${ext}' == 'png'    Set Test Variable    ${decoder}    pngdec

        ${cmd}=    Set Variable    gst-launch-1.0 -v filesrc location=${IMGPath}/${img} ! ${decoder} ! imagefreeze ! videoconvert ! autovideosink &\n
        SerialLibrary.Write Data    ${cmd}
        Sleep    1
        ${gstplay_pid}=    SerialLibrary.Read All Data    UTF-8
        ${RE_GSTPID}=       Get Regexp Matches    ${gstplay_pid}           \\[\\d+\]\\s+(\\d+)    1
        ${GSTPlay_PID}=    Get From List    ${RE_GSTPID}       0
        Sleep    3
        Log     Terminating gst play PID: ${GSTPlay_PID}    console=${DEBUG_LOG}
        SerialLibrary.Write Data    kill -9 ${GSTPlay_PID}${\n}
        Sleep    1
        ${gstkill_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${gstkill_log}
        Should Not Contain Any    ${gstkill_log}      @{play_errs} 
    END

FBTEST
    SerialLibrary.Write Data    echo 0 > /sys/class/graphics/fb0/blank${\n}
    Sleep    1
    SerialLibrary.Write Data    systemctl stop weston > /dev/null 2>&1&${\n}
    Sleep    2
   
    Log     \n Start FB testing...    console=${DEBUG_LOG}
    FOR    ${color}    IN    @{COLORS}
        SerialLibrary.Write Data    fb-test -f 0 -${color}${\n}
        #SerialLibrary.Write Data    fb-test -f 2 -${color}${\n}
    
        Sleep    3
    END
    SerialLibrary.Write Data    systemctl restart weston${\n}


Suspend Key
    Log      ${SPACE}Suspend System    console=${DEBUG_LOG}
    Set Resume DUT from Console And Set DUT to Sleep
    Wake Up DUT from Sleep
    Log     ${SPACE}Resume from System    console=${DEBUG_LOG} 
    Sleep    10


Fucntion Check With Suspend
    FOR     ${counter}     IN RANGE    2
       
        Sleep    1
        GLMark2 Test    10
        Download Image Pattern
        Img Patterns Test
        #FBTEST
        LCD Backlight Test
        Suspend Key
    END



LVDS Test
    Log    \n==========Start LVDS Display Test==========    console=${DEBUG_LOG}
    
    Fucntion Check With Suspend
    
TTL Test
    Log    \n==========Start TTL Display Test==========    console=${DEBUG_LOG}
    
    Fucntion Check With Suspend