=========================================================================
 Copyright 2025 Technexion Ltd.
 Test Case No      : Case TNPT-TBD
 Category          : Function - GPIO Control Test
 Script name       : Gpio_Control_Test.robot
 Author            : Lance
 Date created      : 20250331
=========================================================================

*** Settings ***
Resource        ../Resources/Common_Params.robot
Library         ../Libraries/Adfruit_FT232_GPIO.py
Library         OperatingSystem

*** Variables ***
#Default GPIO PIN Define in EDM-G-WB and EDM-G-WIZARD
#GPIO_P249    gpiochip3    line6
#GPIO_P251    gpiochip3    line7
#GPIO_P255    gpiochip3    line9


# This test is required the external device is the Adafruit FH232H 
# GPIO Pin Mapping - EDM-G-WB, need to check with the baseboard's GPIO Pin Mapping
#follwing rule are the pin mappings
#C0 <> VH_22    GPIO_249    gpiochip3    line6
#C1 <> VH_26    GPIO_251    gpiochip3    line7
#C2 <> VH_32    GPIO_255    gpiochip3    line9

&{GPIO_249}    ft232_pin=C0    chip=1    line=8    vh_pin=VH_22
&{GPIO_251}    ft232_pin=C1    chip=1    line=9    vh_pin=VH_26

#Conflict with RTC_INT
#&{GPIO_255}    ft232_pin=C2    chip=3    line=9    vh_pin=VH_32

&{GPIO_MAP}    GPIO_249=${GPIO_249}    GPIO_251=${GPIO_251}    #GPIO_255=${GPIO_255}



*** Keywords ***
Test GPIO Input Mode
    [Arguments]    ${gpio_name}
    #${ft232_pin}=    Set Variable    ${GPIO_MAP[${gpio_name}]["ft232_pin"]}
    #${chip}=    Set Variable    ${GPIO_MAP[${gpio_name}]["chip"]}
    #${line}=    Set Variable    ${GPIO_MAP[${gpio_name}]["line"]}
    ${gpio_dict}=    Get From Dictionary    ${GPIO_MAP}    ${gpio_name}
    ${ft232_pin}=       Get From Dictionary    ${gpio_dict}    ft232_pin
    ${chip}=        Get From Dictionary    ${gpio_dict}    chip
    ${line}=        Get From Dictionary    ${gpio_dict}    line    
    ${vh_pin}=        Get From Dictionary    ${gpio_dict}    vh_pin
    
    # Test High State
    Log    VH PIN High: ${vh_pin}
    Set_Pin_As_Output    ${ft232_pin}
    Set_Pin_High    ${ft232_pin}
    #SerialLibrary.Write Data    gpioget -c ${chip} ${line}${\n}
    SerialLibrary.Write Data    sudo gpioget ${chip} ${line}${\n}
    Sleep    1
    ${output}=    SerialLibrary.Read All Data    UTF-8

    @{output_lines}=    Split To Lines    ${output}
    #Retrive the pin state of the 2nd line
    ${state_outline}=    Get From List    ${output_lines}    -2
    ${pin_status}=       Get Regexp Matches    ${state_outline}    \\d+
    Log    ${pin_status}[0]
    #Check the pin state
    Should Be Equal    ${pin_status}[0]    1

    # Test Low State
    Log    VH PIN Low : ${vh_pin}
    Set_Pin_Low    ${ft232_pin}
    SerialLibrary.Write Data    sudo gpioget ${chip} ${line}${\n}
    Sleep    1
    ${output}=    SerialLibrary.Read All Data    UTF-8
    @{output_lines}=    Split To Lines    ${output}
    #Retrive the pin state of the 2nd line
    ${state_outline}=    Get From List    ${output_lines}    -2
    ${pin_status}=       Get Regexp Matches    ${state_outline}    \\d+
    Log    ${pin_status}[0]
    #Check the pin state
    Should Be Equal    ${pin_status}[0]    0

Test GPIO Output Mode
    [Arguments]    ${gpio_name}
    ${gpio_dict}=    Get From Dictionary    ${GPIO_MAP}    ${gpio_name}
    ${ft232_pin}=       Get From Dictionary    ${gpio_dict}    ft232_pin
    ${chip}=        Get From Dictionary    ${gpio_dict}    chip
    ${line}=        Get From Dictionary    ${gpio_dict}    line    
    ${vh_pin}=        Get From Dictionary    ${gpio_dict}    vh_pin
    
    # Test Pull High
    Set Pin As Input    ${ft232_pin}
    Sleep    0.5
    SerialLibrary.Write Data    sudo gpioset ${chip} ${line}=1${\n}
    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Sleep    1
    ${pin_state}=    Read_Pin    ${ft232_pin}
    Run Keyword And Continue On Failure    Should Be True   ${pin_state}
    SerialLibrary.Write Data    sudo killall gpioset${\n}
    Sleep    0.5

    # Test Pull Low
    Set Pin As Input    ${ft232_pin}
    Sleep    0.5
    SerialLibrary.Write Data    sudo gpioset ${chip} ${line}=0${\n}
    SerialLibrary.Read Until    ${Debian_TERMINATOR}
    Sleep    1
    ${pin_state}=    Read_Pin    ${ft232_pin}
    Run Keyword And Continue On Failure    Should Not Be True   ${pin_state}
    #SerialLibrary.Write Data    sudo killall gpioset${\n}
    Sleep    0.5

Verify GPIO Input Functionality
    [Arguments]    ${gpio_name}
    [Documentation]    Verifies that the GPIO pin works correctly in input mode
    Test GPIO Input Mode    ${gpio_name}

Verify GPIO Output Functionality
    [Arguments]    ${gpio_name}
    [Documentation]    Verifies that the GPIO pin works correctly in output mode
    Test GPIO Output Mode    ${gpio_name}


GPIO Pin Input Verification
    FOR    ${gpio_name}    IN    @{GPIO_MAP.keys()}
        Log    Testing ${gpio_name}
        
        # Test Input Mode
        Run Keyword And Continue On Failure    Verify GPIO Input Functionality    ${gpio_name}
        Sleep    1
        
        # Test Output Mode
        #Run Keyword And Continue On Failure    Verify GPIO Output Functionality    ${gpio_name}
        #Sleep    1
    END


GPIO Pin Output Verification
    FOR    ${gpio_name}    IN    @{GPIO_MAP.keys()}
        Log    Testing ${gpio_name}
        
        # Test Input Mode
        #Run Keyword And Continue On Failure    Verify GPIO Input Functionality    ${gpio_name}
        #Sleep    1
        
        # Test Output Mode
        Run Keyword And Continue On Failure    Verify GPIO Output Functionality    ${gpio_name}
        Sleep    1
    END


#----orginal test case  and keywords
#VH_22 GPIO_249 - Input Test
#    Set Pin As Output    C0
#    Set Pin High    C0
#    SerialLibrary.Write Data    gpioget -c 3 6${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${output}
#    Should Contain    ${output}    active

#    Set Pin As Output    C0
#    Set Pin Low    C0
#    SerialLibrary.Write Data    gpioget -c 3 6${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${output}
#    Should Contain    ${output}    inactive

#VH_26 GPIO_251 - Input Test
#    Set Pin As Output    C1
#    Set Pin High    C1
#    SerialLibrary.Write Data    gpioget -c 3 7${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Should Contain    ${output}    active

#    Set Pin As Output    C1
#    Set Pin Low    C1
#    SerialLibrary.Write Data    gpioget -c 3 7${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${output}
#    Should Contain    ${output}    inactive

#VH_32 GPIO_255 - Input Test
#    Set Pin As Output    C2
#    Set Pin High    C2
#    SerialLibrary.Write Data    gpioget -c 3 9${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${output}
#    Should Contain    ${output}    active

#    Set Pin As Output    C2
#    Set Pin Low    C2
#    SerialLibrary.Write Data    gpioget -c 3 9${\n}
#    Sleep    1
#    ${output}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${output}
#    Should Contain    ${output}    inactive


#VH_22 GPIO_249 - Output Test
#    Set Pin As Input    C0
    
    #Pull High
#    Sleep    0.5
#    SerialLibrary.Write Data    gpioset -c 3 6=0&${\n}
#    ${vh22_pin_state}=    Read Pin    C0
#    Log    ${vh22_pin_state}    console=${DEBUG_LOG}
#    #Pull Low
#    SerialLibrary.Write Data    killall gpioset${\n}
#    Sleep    1
#    ${gpioset_kill_log}=    SerialLibrary.Read All Data    UTF-8
#    Log    ${gpioset_kill_log}    console=${DEBUG_LOG}
#    #Pull Low
#    Sleep    0.5
#    SerialLibrary.Write Data    gpioset -c 3 6=1&${\n}
#    ${vh22_pin_state}=    Read Pin    C0
#    Log    ${vh22_pin_state}    console=${DEBUG_LOG}
#    #Pull Low
#    SerialLibrary.Write Data    killall gpioset${\n}
#    Sleep    1
#    ${gpioset_kill_log}=    SerialLibrary.Read All Data    UTF-8














