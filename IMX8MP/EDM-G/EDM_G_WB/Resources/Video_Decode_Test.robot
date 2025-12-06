=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : TNPT-125 VPU Video Decode Test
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
&{VIDEO_FILE_MAPS}    H264_HD_24FPS=blackpink_720_H264_23_97fps.mp4    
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


*** Keywords *** 
Test Video Downloader
    [Arguments]    ${video_file}
    #Check if the video file exists
    SerialLibrary.Write Data    ls ${video_file}${\n}
    ${file_chk_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${file_chk_log}    console=${DEBUG_LOG}
    ${file_chk_stat}=    Run Keyword And Return Status    Should Not Contain    ${file_chk_log}    'No such file or directory'
    IF    ${file_chk_stat} == ${False}
        Log To Console    Video file ${video_file} does not exist, downloading...
        SerialLibrary.Write Data    wget -O ${video_file} http://${DL_SERVER_IP}/Videos/${video_file}${\n}
        ${vid_dl_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Log    ${vid_dl_log}    console=${DEBUG_LOG}
        #Run Keyword And Continue On Failure    Should Contain    ${vid_dl_log}    '${video_file}' saved
        SerialLibrary.Write Data    sync${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ELSE
        Log To Console    Video file ${video_file} already exists, skipping download.
    END

    # SerialLibrary.Write Data    wget -O ${video_file} http://${DL_SERVER_IP}/Videos/${video_file}${\n}
    # ${vid_dl_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    # Log    ${vid_dl_log}    console=${DEBUG_LOG}
    # #Run Keyword And Continue On Failure    Should Contain    ${vid_dl_log}    '${video_file}' saved
    # SerialLibrary.Write Data    sync${\n}
    # Sleep    3

Test Video Playback
    [Arguments]    ${video_file}
    @{play_errs}=    Create List    ERROR     error     Error
    #re-write test with gst-play-1.0
    SerialLibrary.Write Data    gst-launch-1.0 uridecodebin uri=file://$(pwd)/${video_file} name=decoder decoder. ! queue ! audioconvert ! audioresample ! pulsesink decoder. ! imxvideoconvert_g2d ! waylandsink&${\n}
    Sleep    10
    SerialLibrary.Write Data    sudo pkill gst-launch-1.0${\n}
    SerialLibrary.Write Data    ${\n}
    #SerialLibrary.Write Data    totem ${video_file}& ${\n}
    #SerialLibrary.Write Data    totem --quit& ${\n}
    ${gstkill_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Sleep    1
    #${gstkill_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${gstkill_log}
    Run Keyword And Continue On Failure    Should Not Contain Any    ${gstkill_log}      @{play_errs}  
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
        Log To Console    VPU TEST : ${vid_file} 
        Log To Console    Video File Download : ${VIDEO_FILE_MAPS}[${vid_file}]
        Test Video Downloader    ${VIDEO_FILE_MAPS}[${vid_file}]
        Log To Console    Play file : ${VIDEO_FILE_MAPS}[${vid_file}]
        Test Video Playback      ${VIDEO_FILE_MAPS}[${vid_file}]
        SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
        SerialLibrary.Reset Output Buffer    ${SERIAL_PORT}
        Sleep    1
    END
    