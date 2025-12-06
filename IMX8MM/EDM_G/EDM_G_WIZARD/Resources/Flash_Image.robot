*** Settings ***
Resource        ../Resources/Common_Params.robot

# Host PC Environment configuration
# For better handling dd and bmaptool flash image process, we need to use serial port to control the UMS mode.
# Thd dd and bmaptool flash image process will be executed in UMS mode.
# In the process of flash image, the Host PC's auto mount function should be disabled prior to the flash image process.
# Disable the auto mount function by using the following command:
# Use the utility - dconf-editor to check the setting.
# sudo gsettings set org.gnome.desktop.media-handling automount false
# sudo gsettings set org.gnome.desktop.media-handling automount-open false
# sudo gsettings set org.gnome.desktop.media-handling autorun-never true
# The Host PC should be rebooted after the setting is changed.

# For the root permission, the Host PC should be configured to allow the user to access the serial port.
# Directly modify the /etc/sudoers file to allow the user to grand root permission.
# Add the following line to the /etc/sudoers file:
# username ALL=(ALL) NOPASSWD: ALL
Library    XML

*** Variables ***
#UMS stop key strokes
${CTRL_C}                 \x03
@{RESIZE_MSGS}    Resizing storage    Resizing task completes.    
#${RESIZE_MSGS}    Resizing task completes.   

#add for newer kernel version
${MSG_AFTER_RESIZE}    reboot: Restarting system
${IMAGES_DIR}    ./Images

*** Keywords ***

Find BZ2 And BMAP Files
    #${TEST_IMAGE}    ${TEST_IMAGE_BMAP}=    JenkinsImgLoad.Find_bz2_and_bmap    ${IMAGES_DIR} 
    ${TEST_IMAGE}    ${TEST_IMAGE_BMAP}=    Find Image Files Bz2 Bmap
    Set Global Variable    ${TEST_IMAGE}
    Set Global Variable    ${TEST_IMAGE_BMAP}
    
Perform Flash Image Process with Bmaptool
    Find BZ2 And BMAP Files
    #Check if the image files exist
    ${img_stat}=    Check Images Existence    ${IMAGES_DIR}/${TEST_IMAGE_BMAP}    ${IMAGES_DIR}/${TEST_IMAGE}
    Run Keyword If    ${img_stat} == ${False}    Fail    Image files do not exist: ${IMAGES_DIR}/${TEST_IMAGE_BMAP}, ${IMAGES_DIR}/${TEST_IMAGE}

    Connect Serial    ${SERIAL_PORT}
    #Send Reboot Command

    #Use PSU to power off the device
    Device GPP-1326 OFF
    Sleep    1
    Device GPP-1326 ON

    ${autobootlog}=    Wait For Boot Message    Normal Boot
    Run Keyword If     ${autobootlog} == ${True}    Send UMS Command
    ${device_found}=    Check USB Device Connected    
    Log    ${device_found}    
    #Should Contain    ${device_found}    ${NXP_DEV_NAME}  
    Should Contain Any    ${device_found}  @{NXP_DEV_NAME}    
    ${device}=    Find UMS Device
    ${bmapflash_log}=    Bmaptool Flash Image To Device    ${IMAGES_DIR}/${TEST_IMAGE_BMAP}     ${IMAGES_DIR}/${TEST_IMAGE}     ${device}
    Disconnect Serial 
    Sleep    5
    SerialLibrary.Open Port
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    1
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    1
    Reset Input Buffer     ${SERIAL_PORT}
    Reset Output Buffer    ${SERIAL_PORT}
    Sleep    1
    SerialLibrary.Write Data    ${\n}boot${\n}
    ${bootlog_fromuboot}=        SerialLibrary.Read Until    ${MSG_AFTER_RESIZE}
    ${booglog_afterresize}=      SerialLibrary.Read Until    ${LOGIN_PROMPT}
    Sleep    2
    #SerialLibrary.Write Data    ${LOGIN_ACC}${\n}${\n}
    SerialLibrary.Write Data    ${Debian_ACC}${\n}${\n}
    Run Keyword And Continue On Failure    Should Contain     ${booglog_afterresize}    ${LOGIN_PROMPT}
    Sleep    3
    #Log    ${bmapflash_log}
    Log    ${bootlog_fromuboot}
    Log    ${booglog_afterresize}

    Should Contain Any    ${bootlog_fromuboot}    @{RESIZE_MSGS}
    Dump df output


Dump df output
    SerialLibrary.Reset Input Buffer    ${SERIAL_PORT}
    SerialLibrary.Reset Output Buffer   ${SERIAL_PORT}
    Sleep    5
    SerialLibrary.Write Data    ${\n}
    SerialLibrary.Write Data    df -h${\n}
    Sleep    1
    ${df_output}=    SerialLibrary.Read All Data    UTF-8
    Log    ${df_output}

Perform Flash Image Process with dd
    Find BZ2 And BMAP Files
    Connect Serial    ${SERIAL_PORT}
    #Send Reboot Command

    #Use PSU to power off the device
    Device GPP-1326 OFF
    Sleep    1
    Device GPP-1326 ON
    ${autobootlog}=    Wait For Boot Message    Normal Boot
    Run Keyword If     ${autobootlog} == ${True}    Send UMS Command
    ${device_found}=    Check USB Device Connected    
    Should Contain Any   ${device_found}    @{NXP_DEV_NAME}
    ${device}=    Find UMS Device
    ${flash_log}=    Dd Flash Image To Device    ${IMAGES_DIR}/${TEST_IMAGE}     ${device}
    Sleep    10
    Disconnect Serial    
    Sleep    5
    SerialLibrary.Open Port
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    1
    SerialLibrary.Write Data    ${CTRL_C}
    Sleep    1
    Reset Input Buffer     ${SERIAL_PORT}
    Reset Output Buffer    ${SERIAL_PORT}
    Sleep    1
    SerialLibrary.Write Data    ${\n}boot${\n}
    Sleep    1
    ${bootlog_fromuboot}=        SerialLibrary.Read Until    ${MSG_AFTER_RESIZE}
    ${booglog_afterresize}=      SerialLibrary.Read Until    ${LOGIN_PROMPT}
    Sleep    2
    #SerialLibrary.Write Data    ${LOGIN_ACC}${\n}${\n}
    SerialLibrary.Write Data    ${Debian_ACC}${\n}${\n}

    Run Keyword And Continue On Failure    Should Contain     ${booglog_afterresize}    ${LOGIN_PROMPT}
    Sleep    3
    #Log    ${flash_log}
    Log    ${bootlog_fromuboot}
    Log    ${booglog_afterresize}
    
    Run Keyword And Continue On Failure    Should Contain Any    ${bootlog_fromuboot}    @{RESIZE_MSGS}
    Dump df output

Check Images Existence
    [Arguments]    ${prog_image_bmap_file}    ${prog_image_file}
    [Documentation]    This keyword checks if the image files exist in the specified directory.
    Log     bmap file : ${prog_image_bmap_file}
    Log     image file : ${prog_image_file}

    ${is_bmap_OK}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${prog_image_bmap_file}
    ${is_image_OK}=    Run Keyword And Return Status    OperatingSystem.File Should Exist   ${prog_image_file}

    IF    ${is_bmap_OK} and ${is_image_OK}
        Log    Image files exist: ${prog_image_bmap_file}, ${prog_image_file}
        ${is_image_OK}=    Set Variable    True
    ELSE
        Log    Image files do not exist: ${prog_image_bmap_file}, ${prog_image_file}  
        ${is_image_OK}=    Set Variable    False
    END

    RETURN    ${is_image_OK}

Find Image Files Bz2 Bmap
    ${found_bz2}=    OperatingSystem.List Files In Directory    ${IMAGES_DIR}    pattern=*.bz2
    ${found_bmap}=    OperatingSystem.List Files In Directory    ${IMAGES_DIR}    pattern=*.bmap
    ${trim_found_bz2}=    Strip String    ${found_bz2}[0]
    ${trim_found_bmap}=    Strip String    ${found_bmap}[0]
    Log    found bz2 file : ${trim_found_bz2}
    Log    found bmap file : ${trim_found_bmap}
    RETURN    ${trim_found_bz2}    ${trim_found_bmap}