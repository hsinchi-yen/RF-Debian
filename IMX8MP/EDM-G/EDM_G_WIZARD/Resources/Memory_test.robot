*** Settings ***
Library        Collections
Resource       ../Resources/Common_Params.robot

*** Variables ***
#define memory usage for testing
# 0.7 means 70%
${TEST_USAGE}=                0.7
#${MEM_TEST_PAUSE}=            35m
${STRESSAPP_TEST_PAUSE}=      600

#memtester runs 10m test requires 9 seconds. (unit: seconds)
${MEM_TEST_REQ_TIME}=    9
${STRESSAPP_TEST_REQ_TIME}=    120

*** Keywords ***
# Memtester Test 
#     Check Memtester Installation
#     ${allocated_mem}=       Get 70P Memory Size
#     ${mem_test_pause}=      Memtester Time Calculator    ${allocated_mem}
#     #Log To Console    pause seconds: ${mem_test_pause}
#     Log    pause seconds: ${mem_test_pause}
#     #${allocated_mem}=    Set Variable       10
#     SerialLibrary.Write Data    memtester ${allocated_mem}m 1${\n}
#     Sleep    ${mem_test_pause}
#     #Sleep    1m
#     #${mem_test_log}=        SerialLibrary.Read All Data     UTF-8
#     ${mem_test_log}=        SerialLibrary.Read Until     ${Debian_TERMINATOR}
#     Log    ${mem_test_log}
#     Should Not Contain    ${mem_test_log}    FAILURE

Memtester Test 
    Check Memtester Installation
    ${allocated_mem}=       Get 70P Memory Size
    ${mem_test_pause}=      Memtester Time Calculator    ${allocated_mem}
    Log    pause seconds: ${mem_test_pause}
    SerialLibrary.Write Data    memtester ${allocated_mem}m 1${\n}
    # #====================================================
    # #For large memory size will take more time and hard to get full result
    # #So, dump the log to a file and read it back to get the final result
    ${Dummy_log}=    Set Variable    uart_memtester.log
    #Check file, if exists, remove it, if not, create it
    ${file_exists}=     Run Keyword And Return Status    OperatingSystem.File Should Exist    ${Dummy_log}
    Run Keyword If    ${file_exists}    OperatingSystem.Remove File    ${Dummy_log} 
    ...    ELSE     Create File    ${Dummy_log}
    
    WHILE    True
        ${mem_test_log}=        SerialLibrary.Read Until    Done
        Should Not Contain    ${mem_test_log}    FAILURE
        #IF     'Done' in '''${mem_test_log}''' 
        IF     'Done' in $mem_test_log 
            Append To File    ${Dummy_log}    ${mem_test_log}     
            #Append To File will generate file if not exist
            BREAK
        ELSE
            Append To File    ${Dummy_log}    ${mem_test_log} 
            CONTINUE
        END
    END
    
    #[Method 1], compress log and attached to html to let user download
    Compress Log With Python    ${Dummy_log}

    #[Method 2] , Get log file and print log to report, but once log became larger , html may out of memory and crashed.
     
    #${final_result_dumpped}=    OperatingSystem.Get File    ${Dummy_log}
    #Log    ${final_result_dumpped}
    
    OperatingSystem.Remove File    ${Dummy_log}
    #======================================================

Stressapptest Test 
    [Arguments]    ${STRESSAPP_TEST_PAUSE}
    Check Stressapptest Installation
    ${allocated_mem}=       Get 70P Memory Size
    Log    Test Memory size: ${allocated_mem}
    #${allocated_mem}=    Set Variable       10
    SerialLibrary.Write Data    stressapptest -M ${allocated_mem} -C 4 -s ${STRESSAPP_TEST_PAUSE} -W${\n}
    Sleep    ${STRESSAPP_TEST_PAUSE}
    #${mem_test_log}=        SerialLibrary.Read All Data     UTF-8
    ${mem_test_log}=        SerialLibrary.Read Until     ${Debian_TERMINATOR}
    Log    ${mem_test_log}
    Should Contain    ${mem_test_log}    PASS

Get 70P Memory Size
    SerialLibrary.Write Data    free -lm | grep Mem: | awk -F ' ' '{{print $4}}'${\n}
    Sleep    3
    ${query_mem_log}=    SerialLibrary.Read All Data    UTF-8    
    ${mem_size}=         Get Regexp Matches    ${query_mem_log}       \\d{3,}
    ${mem_digits}=       Convert To Number    @{mem_size}
    ${test_size}=        Evaluate    int(${mem_digits} * ${TEST_USAGE})
    ${Return_size}=      Convert To String    ${test_size}
    RETURN    ${Return_size}

Memtester Time Calculator
    [Arguments]    ${given_size}
    ${given_size}=    Convert To Number    ${given_size}
    #9 seconds for 10m memory size, excluded the read until default 30 seconds.
    ${need_time}=    Evaluate    int(((${given_size} - 30) / 10)*${MEM_TEST_REQ_TIME})
     ${need_time}=    Convert To String     ${need_time}
    Log    ${need_time}
    RETURN     ${need_time}

#handling download the stressapptest binary from external git server
Check Stressapptest Installation
    [Documentation]    Check if the stressapptest utility is installed
    #SerialLibrary.Write Data    sudo find /usr/local/ | grep stressapptest | wc -l${\n}
    SerialLibrary.Write Data    which stressapptest${\n}
    ${stressapptest_check_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}

    #fetch the number of stressapptest files
    ${stressapptest_installed}=    Run Keyword And Return Status    Should Contain    ${stressapptest_check_log}    /usr/local/bin/stressapptest
    #${stressapptest_count}=    Get Regexp Matches    ${stressapptest_check_log}    \\d+
    #Using more precise regex to fetch the number of stressapptest files
    #${stressapptest_count}=    Get Regexp Matches    ${stressapptest_check_log}    (?m)^\\s*(\\d+)\\s*
   # ${stressapptest_count}=    Convert To Integer    ${stressapptest_count}[0]    

    Log    ${stressapptest_installed}    console=${DEBUG_LOG}
    IF    ${stressapptest_installed} == ${False}
        Log    Stressapptest utility is not installed, installing now...    console=${DEBUG_LOG}
        SerialLibrary.Write Data    sudo apt install -y git${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    git clone https://github.com/stressapptest/stressapptest.git${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    cd stressapptest && ./configure${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    make${\n}
        Sleep    10
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    sudo make install${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        SerialLibrary.Write Data    cd..${\n}
        #SerialLibrary.Write Data    rm -rf stressapptest${\n}
        Sleep    1
        ${stressapptest_check_log}=    SerialLibrary.Read All Data    UTF-8
        Log    ${stressapptest_check_log}    console=${DEBUG_LOG}
        Log    Stressapptest utility installation completed.    console=${DEBUG_LOG}
    ELSE
        Log    Stressapptest utility is already installed.    console=${DEBUG_LOG}
    END
          
#handling download the memtester utility from apt-get
Check Memtester Installation
    [Documentation]    Check if the memtester utility is installed
    SerialLibrary.Write Data    dpkg -l | grep memtester${\n}
    #Sleep    3    
    ${memtester_check_log}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}

    #fetch the number of memtester files
    ${memtester_installed}=    Run Keyword And Return Status    Should Contain    ${memtester_check_log}    Utility for testing the memory subsystem
    Log    ${memtester_check_log}    console=${DEBUG_LOG}
    IF    ${memtester_installed} == ${False}
        #if memtester is not installed, install it
        Log    Memtester utility is not installed, installing now...   console=${DEBUG_LOG}
        SerialLibrary.Write Data    sudo apt install -y memtester${\n}
        SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Sleep    1
        ${memtester_check_log}=    SerialLibrary.Read All Data     UTF-8
        Log     ${memtester_check_log}   console=${DEBUG_LOG}
        Log     Memtester utility installation completed.   console=${DEBUG_LOG}
    ELSE
        Log    Memtester utility is already installed.   console=${DEBUG_LOG}
    END
    


# Compress With Python
# Compresses the specified file using gzip, encodes the compressed data in base64,
# and generates an HTML download link for the compressed file.
#
# Arguments:
#   ${file_path}    Path to the file to be compressed.
#   ${description}  (Optional) Description to display in the download link. Defaults to "Log File".
#
# The resulting HTML link allows users to download the compressed file directly from the log.
# Compresses a file using gzip and encodes it in base64, then logs a download link in HTML format.
Compress Log With Python
    [Arguments]    ${file_path}     ${description}=Log File

    ${compressed_data}=    Evaluate
    ...    __import__('base64').b64encode(__import__('gzip').compress(open(r'''${file_path}''', 'rb').read())).decode('utf-8')

    ${download_link}=    Set Variable
    ...    <a href="data:application/gzip;base64,${compressed_data}" download="compressed_log.gz">📁 Download ${description}</a>

    Log    ${download_link}    HTML