=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : TNPT-196 Audio Codec Sample Rate Test
 Category          : Functional Test  
 Script name       : Audio_Codec_Sample_Rate_Test.robot
 Author            : Raymond
 Date created      : 20241104
=========================================================================

*** Settings ***
Library    String
Resource          ../Resources/Common_Params.robot



*** Variables ***

${Audio_Codec_SCRIPT}       Audio_codec_test.sh
${DL_SERVER_IP}         10.88.88.229
@{Audio_Sample_rate_files}    
...    Direct_8000    Direct_11025    Direct_16000    Direct_22050     Direct_32000     Direct_44100    Direct_48000 
...    CPU_8000    CPU_11025    CPU_16000    CPU_22050     CPU_32000     CPU_44100    CPU_48000 
*** Keywords *** 
Audio Codec Sample Rate Test
    Download Audio Codec Script
    Log     \nStart playing 5s for each Audio codec sample files...\n    console=${DEBUG_LOG}
    SerialLibrary.Write Data    bash ${Audio_Codec_SCRIPT}${\n}
    
    Read SerialConsole and output
   
Read SerialConsole and output
    FOR    ${files}    IN    @{Audio_Sample_rate_files}
        ${line}=    SerialLibrary.Read Until    PASS
        Log     ${line}    console=${DEBUG_LOG}
        IF    'FAIL' in '''${line}'''    Fail
        IF    '${TERMINATOR}' in '''${line}'''    BREAK
    END   
Download Audio Codec Script
    SerialLibrary.Write Data    ifconfig -a | grep -E "end|eth|mlan|wlan" -A 2${\n}
    Sleep    1
    ${chklog}=    SerialLibrary.Read All Data    UTF-8
    Log    ${chklog}

    ${conn_stat}=    Run Keyword And Return Status    Should Match Regexp    ${chklog}    inet\ \\w+.\\w+.\\w+.\\w+

    IF    ${conn_stat} == $True
          SerialLibrary.Write Data    wget -O ${Audio_Codec_SCRIPT} http://${DL_SERVER_IP}/RF_TestScripts/${Audio_Codec_SCRIPT}${\n}
          Sleep    1

          ${dl_log}=    SerialLibrary.Read Until    ${TERMINATOR}
          Log    ${dl_log} 
    ELSE    
        Log    Internal LAN/WLAN Connection is ${conn_stat}
        Fail
    END


        
