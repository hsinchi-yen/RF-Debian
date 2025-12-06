=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : TNUT-88 VPU Video Decode Test
 Category          : Functional Test  
 Script name       : Video_Decode_Test.robot
 Author            : Raymond
 Date created      : 20250217
=========================================================================
Revised: 20250325, Lance Yen
For Better Readability and test flow handling.
-------------------------------------------------------------------------

*** Settings ***
Library    String
Resource          ../Resources/Common_Params.robot

*** Variables ***
&{VIDEO_FILE_MAPS}    
...    H264_HD_24FPS=blackpink_720_H264_23_97fps.mp4    
...    H264_HD_25FPS=big_buck_bunny_720p_H264_AAC_25fps_3400K.mp4
...    H264_FHD_30FPS=Peru_1080p_H264_30fps.mkv
...    H264_FHD_25FPS=big_buck_bunny_1080p_H264_AAC_25fps_7200K.mp4
...    H265_FHD_30FPS=Jellyfish_1080_H265_30fps.mp4
...    H265_FHD_24FPS=elephants-dream_1080p_H265_24fps.mkv
...    H265_HD_30FPS=Big_Buck_Bunny_720_H265_30fps.mp4
...    VP8_HD_25FPS=big_buck_bunny_720p_VP8_VORBIS_25fps_3900K.webm
...    VP8_FHD_25FPS=big_buck_bunny_1080p_VP8_VORBIS_25fps_7800K.webm
...    VP9_FHD_59FPS=Peru_1080p_VP9_59_94fps.webm 

${DL_SERVER_IP}         10.88.88.229
${PLAYBACK_TERMINATOR}  playing for

${GST_PLAY_PID_Name}    gst-play

${ESC}    \x1B
*** Keywords *** 
Test Video Downloader
    [Arguments]    ${video_file}
    SerialLibrary.Write Data    wget -O ${video_file} http://${DL_SERVER_IP}/Videos/${video_file}${\n}
    
    FOR     ${counter}     IN RANGE    1    4  #read until takes 1 minute and 3 loops take 3 minutes for download time check
        ${vid_dl_log}=    SerialLibrary.Read Until    ${TERMINATOR}
        IF    'saved' in $vid_dl_log
            Log    ${vid_dl_log}    console=${DEBUG_LOG}
            BREAK
        ELSE
            CONTINUE
        END
    END
    #Run Keyword And Continue On Failure    Should Contain    ${vid_dl_log}    '${video_file}' saved
    Run Keyword And Continue On Failure    Should Contain    ${vid_dl_log}    ‘${video_file}’ saved
    SerialLibrary.Write Data    sync${\n}
    Sleep    3

Test Video Playback
    
    [Arguments]    ${video_file}
    @{play_errs}=    Create List    ERROR     error     Error
    SerialLibrary.Write Data    gst-play-1.0 ${video_file}${\n}
    Sleep    10

    #quit playing by ESC key
    SerialLibrary.Write Data    ${ESC}

    # SerialLibrary.Write Data    ps | awk '/${GST_PLAY_PID_Name}/ {print $1}'${\n}
    # Sleep    1
    # ${gstplay_pid}=    SerialLibrary.Read All Data    UTF-8
    # ${RE_GSTPID}=       Get Regexp Matches    ${gstplay_pid}           \\[\\d+\]\\s+(\\d+)    1
    # ${GSTPlay_PID}=    Get From List    ${RE_GSTPID}       0

    # Log    Terminating gst play PID: ${GSTPlay_PID}    console=${DEBUG_LOG}
    # Sleep    15
    # SerialLibrary.Write Data    kill -9 ${GSTPlay_PID}${\n}
    # Sleep    1
    ${gstkill_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${gstkill_log}
   
     # filter known issue
    ${filtered_log}=    Replace String    ${gstkill_log}    ERROR: v4l2 capture: slave not found!    <KNOWN_ISSUE_IGNORED>

    # check whether included any errors 
    Should Not Contain Any    ${filtered_log}    @{play_errs} 
    #Run keyword and continue on failure    Should Not Contain Any    ${filtered_log}    @{play_errs} 
    
    #${end_play}=    Set Variable    ${False}
    #WHILE    ${end_play} == ${False}
    #    ${vid_play_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    #    ${end_play}=    Run Keyword And Return Status    Should Contain    ${vid_play_log}    ${PLAYBACK_TERMINATOR}
    #    #Log To Console     end_play:${end_play}
    #    Log    ${vid_play_log}    console=${DEBUG_LOG}
    #END 
    #Run Keyword And Continue On Failure    Should Contain    ${vid_play_log}    ${PLAYBACK_TERMINATOR}

Video Decode Test
    FOR    ${vid_file}    IN    @{VIDEO_FILE_MAPS}
        #Log    ${VIDEO_FILE_MAPS}[${vid_file}]
        Log     VPU TEST : ${vid_file}     console=${DEBUG_LOG}
        Log    Video File Download : ${VIDEO_FILE_MAPS}[${vid_file}]    console=${DEBUG_LOG}
        Test Video Downloader    ${VIDEO_FILE_MAPS}[${vid_file}]
        Log    Play file : ${VIDEO_FILE_MAPS}[${vid_file}]    console=${DEBUG_LOG}
        Test Video Playback      ${VIDEO_FILE_MAPS}[${vid_file}]
        SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
        SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
        Sleep    1
    END
    