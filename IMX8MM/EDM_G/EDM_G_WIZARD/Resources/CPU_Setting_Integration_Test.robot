*** Comments ***
=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT-911
 Category          : Function Test  
 Script name       : CPU_Setting_Integration_Test.robot
 Author            : Raymond 
 Date created      : 20250725
=========================================================================
Draft 20250725    Raymond
-Set CPU Core/Frequency for each and do CPU performance 
-Print each performance result into html table 

Modified 20250730    Raymond
-added power consumption for each run before CPU performance test

Function Diagram: 
CPU_Setting_Integration_Test
│
└───> Test All Available CPU Core Frequency Governor    [Input: maxcpus]
      │
      ├───> Get CPU Working Cores  
      ├───> Get CPU Available Frequency
      ├───> Get CPU Available Governor
      ├───> Power Consumption with Idle Mode
      ├───> Power Consumption with CPU Load
      ├───> CPU Performance Test
      └───> Parse Sysbench CPU Result                  [Inputs: output, maxcpus, freq_item, governor_item]
      │     └───> Append results to ${cpu_per_test}   [Each entry is an HTML <td>...</td> row]
      │
      └───> Suspend/Resume 
Print CPU Test Result HTML Table
└───> Loop over ${cpu_per_test}, wrap each in <tr>...</tr>, and generate full HTML table

-------------------------------------------------------------------------

*** Settings ***
Library        Collections
Library        DateTime
Library        Process
Resource       ../Resources/Common_Params.robot

*** Variables ***

@{cpu_per_test}   #Save result for each count


*** Keywords ***
Uboot Operation 
    #Use PSU to power off the device
    Device GPP-1326 OFF
    Sleep    1
    Device GPP-1326 ON
    ${bootlog}=    SerialLibrary.Read Until     ${PRIOR_UBOOT_PROMPT}
    Log        ${bootlog}
    ${is_prior_uboot}=    Run Keyword And Return Status    Should Contain    ${bootlog}   ${PRIOR_UBOOT_PROMPT}
    IF    ${is_prior_uboot} == $True
        SerialLibrary.Write Data    ${\n}${\n}
        ${uboot_log}=    SerialLibrary.Read Until    ${UBOOT_PROMPT}
        Run Keyword And Continue On Failure    Should Contain    ${uboot_log}    ${UBOOT_PROMPT}
     
    ELSE
        Log    Fail to enter uboot Mode
    END

Get CPU Working Cores

    SerialLibrary.Write Data    cpufreq-info -a${\n} 
    ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${cpu_ids}=   Get Regexp Matches    ${output}    \\b\\d\\b
    RETURN   ${cpu_ids}

# Get CPU Available Frequency 
#     SerialLibrary.Write Data    cpufreq-info -s${\n} 
#     ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
#     ${cpu_freq}=   Get Regexp Matches    ${output}    (\\d+)(?=:)    #get numbers before ":" but not included ":"
#     RETURN   ${cpu_freq}

Get CPU Available Frequency
    SerialLibrary.Write Data    cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_frequencies${\n} 
    ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${lines}=    Split To Lines    ${output}
    ${freq_line}=    Get From List    ${lines}    -2    
    ${cpu_freq}=    Get Regexp Matches    ${freq_line}    \\b\\d+\\b
    RETURN   ${cpu_freq}

Get CPU Available Governor
    SerialLibrary.Write Data    cpufreq-info -g${\n} 
    ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    ${lines}=    Split To Lines    ${output}
    ${governor_line}=    Get From List    ${lines}    1    # get governor list from second line
    ${governors}=    Split String    ${governor_line}    ${SPACE}
    RETURN   ${governors}
    
Get CPU Config Info
    SerialLibrary.Write Data    cpufreq-info -o${\n} 
    ${cpu_config_output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Log    ${cpu_config_output}
    RETURN    ${cpu_config_output}
    


Get Current CPU Frequency
    SerialLibrary.Write Data    cpufreq-info -f${\n} 
    Sleep    1
    ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    @{lines}=    Split To Lines    ${output}
    ${cpu_cur_freq}=      Get From List    ${lines}    1
    Log    ${cpu_cur_freq}

Get CPU Total Cores
    SerialLibrary.Write Data     grep processor /proc/cpuinfo | wc -l${\n}
    Sleep    1
    ${data}=    SerialLibrary.Read All Data    UTF-8
    @{lines}=    Split To Lines    ${data}
    ${CPU_Num}=      Get From List    ${lines}    1
    Log    ${CPU_Num}
    RETURN    ${CPU_Num}



CPU_Setting_Integration_Test
    SW Package Check    cpufrequtils
    ${CPU_NUM}=    Get CPU Total Cores
    ${CPU_NUM_new}=    Evaluate    ${CPU_NUM} + 1
    FOR    ${maxcpus}    IN RANGE     1    ${CPU_NUM_new}   
        Uboot Operation
        #SerialLibrary.Write Data    setenv extraargs maxcpus=${maxcpus}${\n}
        SerialLibrary.Write Data    setenv othbootargs maxcpus=${maxcpus}${\n}    #For debian system used
        Sleep    0.2
        # SerialLibrary.Write Data    setenv mmcargs 'setenv bootargs \${jh_clk} console=\${console} root=\${mmcroot} \${extraargs}'${\n}
        # Sleep    0.2
        SerialLibrary.Write Data    saveenv${\n}
        Sleep    0.2
        SerialLibrary.Write Data    boot${\n}
        Sleep    0.2
        Booting time record and wait for login

 
        Reset Input Buffer
        Reset Output Buffer
        @{CPU_ID}=    Get CPU Working Cores
        ${count}=    Get Length    ${CPU_ID}
        
        IF    ${count} == ${maxcpus}
            Log     CPU Core Match = ${count} 
            Test All Available CPU Core Frequency Governor    ${count}
        ELSE
            Fail    CPU core setting is wrong
        END
    END
Test All Available CPU Core Frequency Governor
    [Arguments]    ${maxcpus}
    # Current governor behavior shows just anyone cpu core set then apply all, so no need to set for all cores
    
    Reset Input Buffer
    Reset Output Buffer
    #Get list of governors
    @{Governor}=    Get CPU Available Governor

    #Random to pick up 2 governor items from the list
    #${Governor_pick2}=    Evaluate    random.sample(${Governor}, 2)    random
    #Log    Selected Governor: ${Governor_pick2}
 
    #Get list of frequency
    @{Frequency}=    Get CPU Available Frequency
    
    FOR    ${governor_item}    IN    @{Governor}
            FOR    ${freq_item}    IN    @{Frequency}
                SerialLibrary.Write Data    sudo sh -c 'echo ${governor_item} > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor'${\n}
                Sleep    0.5
                SerialLibrary.Write Data    sudo sh -c 'echo ${freq_item} > /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq'${\n}
                #Sleep    0.5
                ${output}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
                Reset Input Buffer
                Reset Output Buffer
                Get CPU Config Info 
                ${idle_pwr}=    Power Consumption with Idle Mode     #idle_pwr value should be returned from the keyword
                ${cpu_burn_pwr}=    Power Consumption with CPU Load  #cpu_burn_pwr value should be returned from the keyword
                ${output}=    Run CPU benchmark Command              #cpu performance output result should be returned from the keyword
                ${sleep_pwr}=    Power Consumption with Suspend Mode     #power consumption means when system is in sleep state
                Parse Sysbench CPU Result    ${output}    ${maxcpus}    ${freq_item}    ${governor_item}    ${idle_pwr}    ${cpu_burn_pwr}    ${sleep_pwr}
                Change Console Log Level
                Log     Suspend System    console=${DEBUG_LOG}
                #Set Resume DUT from Console And Set DUT to Sleep
                #Set DUT to Suspend handle
                #Wake Up DUT from Sleep
                #Log     Resume from System    console=${DEBUG_LOG} 
                #Sleep    10
            END
    END
         
   
Parse Sysbench CPU Result
    [Arguments]    ${output}    ${maxcpus}    ${freq_item}    ${governor_item}    ${idle_pwr}    ${cpu_burn_pwr}    ${sleep_pwr}

    ${cpu_speed_list}=    Get Regexp Matches    ${output}    events per second:\\s*([0-9.]+)
    ${cpu_speed}=         Get From List         ${cpu_speed_list}    0
    ${cpu_speed}=    Strip String    ${cpu_speed}    characters=events per second:${SPACE}

    ${min_latency_list}=  Get Regexp Matches    ${output}    (?m)^\\s*min:\\s*([0-9.]+)
    ${min_latency}=       Get From List         ${min_latency_list}    0
    ${min_latency}=    Strip String    ${min_latency}    characters=min:${SPACE}

    ${avg_latency_list}=  Get Regexp Matches    ${output}    (?m)^\\s*avg:\\s*([0-9.]+)
    ${avg_latency}=       Get From List         ${avg_latency_list}    0
    ${avg_latency}=    Strip String    ${avg_latency}    characters=avg:${SPACE}

    ${max_latency_list}=  Get Regexp Matches    ${output}    (?m)^\\s*max:\\s*([0-9.]+)
    ${max_latency}=       Get From List         ${max_latency_list}    0
    ${max_latency}=    Strip String    ${max_latency}    characters=max:${SPACE}
    
    Log Many    CPU Speed: ${cpu_speed}    Min Latency: ${min_latency}    Avg Latency: ${avg_latency}    Max Latency: ${max_latency}   

   
    Append To List    ${cpu_per_test}    
    ...    <td>${maxcpus}</td><td>${freq_item}</td><td>${governor_item}</td><td>${cpu_speed}</td><td>${min_latency}</td><td>${avg_latency}</td><td>${max_latency}</td><td>${idle_pwr}</td><td>${cpu_burn_pwr}</td><td>${sleep_pwr}</td>



Print CPU Test Result HTML Table
 
    # Create a list to hold the HTML table elements
    ${table}=    Create List
    # Add the opening table tag with styling for borders and alignment
    Append To List    ${table}    <table border="1" style="border-collapse:collapse;text-align:center;">
    # Add the header row with column titles
    Append To List    ${table}    <tr><th>CPU Num</th><th>Frequency</th><th>Governor</th><th>CPU Speed(sec)</th><th>Min latency</th><th>Avg latency</th><th>Max latency</th><th>Idle Power(Watt)</th><th>CPU load Power(Watt)</th><th>Suspend Power(Watt)</th></tr>
    
    # Loop through each test result and add as a table row
    FOR    ${row}    IN    @{cpu_per_test}
        ${tr}=    Catenate    <tr>${row}</tr>
        Append To List    ${table}    ${tr}

    END
    # Add the closing table tag
    Append To List    ${table}    </table>
    # Join all table elements with newlines and log as HTML
    ${html}=    Catenate    SEPARATOR=\n    @{table}
    Log    ${html}    html=True




