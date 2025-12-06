=========================================================================
 Copyright 2024 Technexion Ltd.
 Test Case No      : Case TNUT-54/55
 Category          : Function 
 Script name       : I2c_Bus_Test.robot
 Author            : Lance
 Date created      : 20240617
=========================================================================
Revised date : 20250120      Raymond  
...    Added Read/Write data into EEPROM function and show progress while writing then compare data 
Revised date : 20250212      Lance
...    Revised the I2C R/W Test case for optimizing the test time and add verification after EEPROM is written
Revised date : 20250617      Raymond
...    For IMX93 series has 0x51/53 pattern to read write, and it may hit some issues while using pico-pi test board
...    Like UART occupied, i2c 0 take slow to read, and there are no SPI/reserved UART support, so remove pico-test for the test

*** Settings ***
Library         String
Library         DateTime
Library         Collections
Resource        ../Resources/Common_Params.robot


*** Variables ***
#EEPROM address on TN134 PI-TEST board 
#@{RW_Pattern}    50    51    52    53   #For R/W 
#${Desired_Pattern}=        50: 50 51 52 53  #For scan 

${all_zero}=    0x00
${all_one}=     0xff

# Use for EEPROM data verification
${verify_pattern_head}=    f0: ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
${verify_pattern_end}=     f0: ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff

#EEPROM address from IMX6 
#@{RW_Pattern}    54    55    56    57   
#${Desired_Pattern}=        50: -- -- -- -- 54 55 56 57  

#EEPROM address from IMX93
@{RW_Pattern}    51    53
${Desired_Pattern}=     50: -- 51 -- 53


@{i2c_read_log_append}   #Save result for each count
*** Keywords ***
I2c Bus Scanning Test
    SerialLibrary.Write Data    i2cdetect -l${\n}
    Sleep    1
    ${i2c_test_log}=    Seriallibrary.Read All Data    UTF-8
    Log    ${i2c_test_log}
    ${i2cs}=    Get I2c buses     ${i2c_test_log}

    FOR    ${i2c_id}    IN    @{i2cs}
        # Added timeout for some case like testing with pico-pi test will stuck at ID 0 
        Seriallibrary.Write Data    timeout 15 i2cdetect -y -r ${i2c_id}${\n}
        Sleep    1
        ${i2c_dump_log}=    Seriallibrary.Read All Data    UTF-8
        Log    ${i2c_dump_log}   
        ${scan_state}=    Run Keyword And Return Status    Should Contain    ${i2c_dump_log}    ${Desired_Pattern}
        #Log To Console    Scan_state:${scan_state}
        IF   ${scan_state} == ${True}
        Log   \nFound Target I2C bus:${i2c_id}\n${i2c_dump_log}    console=${DEBUG_LOG}
        Set Global Variable    ${i2c_id}
        Exit For Loop
        Continue For Loop If    ${scan_state} == ${False}
        END
    END
    #Log To Console    ext:Scan_state:${scan_state}
    Should Be True    ${scan_state} == ${True}
#    I2C EEPROM write
#    I2C EEPROM read
Get I2c buses
    [Arguments]    ${i2clist_log}
    Log    ${i2clist_log}
    @{i2clist}=    Split To Lines    ${i2clist_log}
    ${i2clist}=    Get Slice From List    ${i2clist}    1
    ${i2clist}=    Get Slice From List    ${i2clist}    end=-1

    ${i2c_id_que}=    Create List

    FOR    ${element}    IN    @{i2clist}

        ${i2cid}=    Get Regexp Matches    ${element}    i2c-(\\d+)
        ${i2cid_number}=    Get From List    ${i2cid}    0
        Log    Extracted i2c number: ${i2cid_number} 

        ${i2c_num}=    Evaluate    __import__('re').search(r'\\d+$', '''${i2cid_number}''').group()
        Log    ${i2c_num}  
        ${i2c_num}=    Convert To String    ${i2c_num}
        Append To List    ${i2c_id_que}    ${i2c_num}       
    END

    RETURN    ${i2c_id_que}
    


Show Progress
    [Arguments]    ${current}    ${total}
    ${percentage}=    Evaluate    int(${current} / ${total} * 100)
    
    IF    ${percentage} == 100
        Log     \rProgress: ${percentage}%        console=${DEBUG_LOG}
        Log     \nWrite Progress is done !    console=${DEBUG_LOG}
    ELSE
        Log     \rProgress: ${percentage}%        console=${DEBUG_LOG}
        Sleep    0.1s  
    END
    
I2C EEPROM write
    [Arguments]    ${w_pattern}
    Log    \nStart to Write data into EEPROM ....    console=${DEBUG_LOG}
    Sleep    2
    ${pattern_len}=    Get Length    ${RW_Pattern}
    ${first_16}=    Set Variable    0
    ${last_16}=    Evaluate    256-16   

    #Log To Console   last_16:${last_16}

    ${total}=    Evaluate    ${pattern_len} * 32 
    ${count}=    Set Variable    ${0}
    
    FOR    ${p}    IN    @{RW_Pattern}
        FOR    ${hex}    IN RANGE    ${first_16}    16
            ${count}=    Evaluate    ${count} + 1
            Show Progress    ${count}    ${total}
            Seriallibrary.Write Data    i2cset -y ${i2c_id} "0x${p}" ${hex} ${w_pattern}${\n}
            Sleep    0.2
        END
        
        FOR    ${hex}    IN RANGE    ${last_16}    256
            ${count}=    Evaluate    ${count} + 1
            Show Progress    ${count}    ${total}
            Seriallibrary.Write Data    i2cset -y ${i2c_id} "0x${p}" ${hex} ${w_pattern}${\n}
            Sleep    0.2
        END
    END
  

I2C EEPROM read
    Log    \n    console=${DEBUG_LOG}
    Log     \nStart to Read data from EEPROM ....    console=${DEBUG_LOG}
    Reset Input Buffer
    Reset Output Buffer
    Sleep    3
    FOR    ${p}    IN    @{RW_Pattern}
        
        Seriallibrary.Write Data    i2cdump -y ${i2c_id} "0x${p}"${\n}
        Sleep    1
        ${i2c_read_log}=    Seriallibrary.Read All Data    UTF-8
        Log    ${i2c_read_log}     console=${DEBUG_LOG}
    END

I2C EEPROM Value Verification
    Log     \n    console=${DEBUG_LOG}
    Log     \nStart to Read data from EEPROM ....    console=${DEBUG_LOG}
    Reset Input Buffer
    Reset Output Buffer
    Sleep    3
    FOR    ${p}    IN    @{RW_Pattern}
        
        Seriallibrary.Write Data    i2cdump -y ${i2c_id} "0x${p}"${\n}
        Sleep    1
        ${i2c_read_log}=    Seriallibrary.Read All Data    UTF-8
        Log    ${i2c_read_log}     console=${DEBUG_LOG}
        Should Contain    ${i2c_read_log}    ${verify_pattern_head}
        Should Contain    ${i2c_read_log}    ${verify_pattern_end}   
        # save each result for each count
        ${html_row}=    Catenate
        ...    <td style="width:80px;"><b>I2C_ID:${i2c_id}<br>Pattern:${p}</b></td>
        ...    <td><pre>${i2c_read_log}</pre></td>
        Append To List    ${i2c_read_log_append}    ${html_row}
    END

I2C EEPROM Write All Zero
    I2C EEPROM write    ${all_zero}

I2C EEPROM Write All Ones
    I2C EEPROM write    ${all_one}


Print I2C Test HTML Table
    # Create a list to hold the HTML table elements
    ${table}=    Create List
    # Add the opening table tag with styling for borders and alignment
    Append To List    ${table}    <table border="1" style="border-collapse:collapse;text-align:left;vertical-align:middle;">
    # Add the header row with column titles
    Append To List    ${table}    <tr><th style="width:80px;">I2C Info</th><th style="width:600px;">I2C Test Result</th></tr>

    # Loop through each test result and add as a table row
    FOR    ${row}    IN    @{i2c_read_log_append}
        Append To List    ${table}    <tr>${row}</tr>
    END

    # Add the closing table tag
    Append To List    ${table}    </table>
    # Join all table elements with newlines and log as HTML
    ${html}=    Catenate    SEPARATOR=\n    @{table}
    Log    ${html}    html=True