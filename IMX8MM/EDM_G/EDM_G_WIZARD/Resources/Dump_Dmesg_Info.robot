*** Comments ***
=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT-912
 Category          : Function Test  
 Script name       : Dump_Dmesg_Info.robot
 Author            : Raymond 
 Date created      : 20250801
=========================================================================
#update by lance for tweaking fiting into the debian on the EDM-G-8MM+EDM-G-WIZARD


*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot

*** Variables ***

@{KEYWORDS}         error    fail    warn    crash    trace    debug    fault     corrupt
@{LABELS}           ERRORS   FAILURES   WARNINGS   CRASHES   TRACES   DEBUG INFO    FAULT    CORRUPT


*** Keywords ***

Dump Dmesg Info 
    ${Dummy_log}=    Set Variable    dmesg.log
    ${file_exists}=     Run Keyword And Return Status    OperatingSystem.File Should Exist    ${Dummy_log}
    Run Keyword If    ${file_exists}    OperatingSystem.Remove File    ${Dummy_log}
    ...    ELSE    Create File    ${Dummy_log}

    SerialLibrary.Write Data    uname -a${\n}
    ${ker_ver_log}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}
    Append To File    ${Dummy_log}     ================= Kernel Version =================\n
    Append To File    ${Dummy_log}     ${ker_ver_log}
   

    SerialLibrary.Write Data    cat /etc/os-release${\n}
    ${os_ver_log}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}
    Append To File    ${Dummy_log}     \n================= OS Build Version =================\n
    Append To File    ${Dummy_log}     ${os_ver_log}
    Append To File    ${Dummy_log}     \n

    SerialLibrary.Write Data    sudo sh -c 'dmesg -T'${\n}
    ${dmesg_log}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}
    Log    ${dmesg_log}
    Append To File    ${Dummy_log}     \n================= Full Dmesg Dump =================\n
    Append To File    ${Dummy_log}     ${dmesg_log}
    Append To File    ${Dummy_log}     \n
    Append To File    ${Dummy_log}     \n[Categorized dmesg Log]

    # Easily to recognize the label and keywords from report 
    FOR    ${label}    ${keyword}    IN ZIP    ${LABELS}    ${KEYWORDS}
    
        Append To File    ${Dummy_log}    \n================= ${label} =================\n
        SerialLibrary.Write Data    sudo sh -c 'dmesg -T | grep -iE ${keyword}'${\n}
        ${filtered_log}=    SerialLibrary.Read Until     ${Debian_TERMINATOR}
        Log    ${filtered_log}
        
        Append To File    ${Dummy_log}    ${filtered_log}
    END

    Compress Log With Python    ${Dummy_log}
    OperatingSystem.Remove File    ${Dummy_log}