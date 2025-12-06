*** Settings ***
Resource          ../Resources/Common_Params.robot
Library         Collections

*** Variables ***
${TEST_SIZE}=        200m
${CHK_WORD}=         Disk stats (read/write):
#sd mmc in imx8mp mmc1
#${SDCARD_LOC}=       /dev/mmcblk1
${SDCARD_BUSINFO}=   /sys/kernel/debug/mmc1/ios 

#emmc in imx8mp mmc2
${EMMC_FILE_LOC}=    /home/root/testfile.tmp
#${EMMC_BUSINFO}=     /sys/kernel/debug/mmc${eMMC_ID}/ios 

#Nvme storage in imx8mp
${NVME_LOC}=         /dev/nvme0n1

*** Keywords ***

Get MMC IDs
    SerialLibrary.Write Data    lsblk -d -n -o NAME | grep '^mmcblk[0-9]$'${\n} 
    ${output}=    SerialLibrary.Read Until    ${TERMINATOR}
    
    ${mmc_ids}=   Get Regexp Matches    ${output}    mmcblk([0-9])
    ${ids}=    Create List
    FOR    ${item}    IN    @{mmc_ids}
        ${id}=    Strip String    ${item}    characters=mmcblk
        Append To List    ${ids}    ${id}
    END
    RETURN   ${ids}

Identify MMC Or SD Card     
    ${mmc_ids}=    Get MMC IDs
    FOR    ${mmcid}    IN    @{mmc_ids}
        SerialLibrary.Write Data    cat /sys/block/mmcblk${mmcid}/device/type 2>/dev/null${\n} 
        ${type}=    SerialLibrary.Read Until    ${TERMINATOR}
        IF    'MMC' in $type
            Log    eMMC is ${mmcid} 
            #Set Test Variable    ${eMMC_ID}    /dev/mmcblk${mmcid}
            Set Test Variable    ${eMMC_ID}    ${mmcid}
        ELSE IF    'SD' in $type
            Log    SD is ${mmcid}
            Set Test Variable    ${SD_ID}    /dev/mmcblk${mmcid}
            
        ELSE IF    '' in $type 
            Log    not present any ID
            Log    Device ${mmcid} type not MMC or SD, or type unknown.
        END
    END
    RETURN     ${SD_ID}    ${eMMC_ID}
 
USB Devices Read And Write Test 
    SW Package Check    fio
    @{test_blks}=    Get Mounted USB Devices
    
    FOR    ${test_blk}    IN    @{test_blks}
        Execute Fio Read Test    ${test_blk}
        Sleep    1
        Execute Fio Write Test   ${test_blk}
        Sleep    1
        Get USB Device Info    ${test_blk}
    END

SDCARD Read And Write Test
    SW Package Check    fio
    ${sd_id}     ${_} =    Identify MMC Or SD Card     #Only get SD ID return value
    #SDCARD Sdio Bus Info Check
    Execute Fio Read Test    ${SD_ID}
    Execute Fio Write Test   ${SD_ID}

Emmc Read And Write Test
    SW Package Check    fio
    Emmc Sdio Bus Info Check
    Execute Fio File Read Test     ${EMMC_FILE_LOC}
    Execute Fio File Write Test    ${EMMC_FILE_LOC}

Nvme Read and Write Test
    SW Package Check    fio
    Execute Fio Read Test    ${NVME_LOC}
    Execute Fio Write Test   ${NVME_LOC}
    
Get Mounted USB Devices
    [Documentation]    Get a list of mounted USB storage devices.
    @{blks}=    Create List
    #SerialLibrary.Write Data   lsblk | grep -E 'sd'${\n}
    SerialLibrary.Write Data     fdisk -l | grep /dev/sd | grep Disk | cut -d ':' -f1 | cut -d ' ' -f2 | sort${\n}
    Sleep    1
    ${lsblk_log}=    SerialLibrary.Read All Data    UTF-8
    #${blk_que}=      Get Regexp Matches     ${lsblk_log}    [^\/]sd\\w
    ${blk_que}=      Get Regexp Matches    ${lsblk_log}    \\/dev\\/sd[a-z]
    
    Run Keyword If    ${blk_que} == []    Fail    No USB storage devices found matching /dev/sd
    #Add error handling 
    FOR    ${element}    IN    @{blk_que}
        ${new_element}=    Replace String    ${element}    \n    /dev/
        Log    ${new_element}
        Append To List    ${blks}    ${new_element}   
    END

    RETURN    ${blks}

    
Execute Fio Read Test
    [Arguments]    ${location}
    SerialLibrary.Write Data    fio --loops=1 --size=${TEST_SIZE} --filename=${location} --stonewall --ioengine=libaio --direct=1 --name=Seqread --bs=1m --rw=read${\n}
    ${Seq_read_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log    ${Seq_read_log}
    Should Contain    ${Seq_read_log}    ${CHK_WORD}
    Sleep    1

Execute Fio Write Test
    [Arguments]    ${location}
    SerialLibrary.Write Data    fio --loops=1 --size=${TEST_SIZE} --filename=${location} --stonewall --ioengine=libaio --direct=1 --name=Seqwrite --bs=1m --rw=write --allow_mounted_write=1${\n}
    ${Seq_write_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log    ${Seq_write_log}
    Should Contain    ${Seq_write_log}    ${CHK_WORD}
    Sleep    1

Get USB Device Info
    [Arguments]    ${location}

    #==========Only fit for yocto 4.0 , it will stay the info and not finish in yocto 5.0 ===========
    #SerialLibrary.Write Data    udevadm info --query=all --name=${location}${\n}  
    #Sleep    2
    #${usb_info}=    Seriallibrary.Read All Data    UTF-8
    #Log    ${usb_info}
    
    SerialLibrary.Write Data    udevadm info --query=all --name=${location} | grep "ID_VENDOR=" | sed 's/E: ID_//g'\n
    Sleep    1
    ${vendor_info}=    Read All Data   UTF-8
    @{lines}=    Split To Lines    ${vendor_info}
    ${vendor_info}=      Get From List    ${lines}    -2
    Log     ${vendor_info} ====> ${location}     console=${DEBUG_LOG}

Execute Fio File Read Test
    [Arguments]    ${location}
    SerialLibrary.Write Data    fio --loops=1 --size=${TEST_SIZE} --filename=${location} --stonewall --ioengine=libaio --direct=1 --name=Seqread --bs=1m --rw=read${\n}
    ${Seq_read_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log    ${Seq_read_log}
    Should Contain    ${Seq_read_log}    ${CHK_WORD}
    Sleep    1

Execute Fio File Write Test
    [Arguments]    ${location}
    SerialLibrary.Write Data    fio --loops=1 --size=${TEST_SIZE} --filename=${location} --stonewall --ioengine=libaio --direct=1 --name=Seqwrite --bs=1m --rw=write --allow_mounted_write=1${\n}
    ${Seq_write_log}=    SerialLibrary.Read Until    ${TERMINATOR}
    Log    ${Seq_write_log}
    Should Contain    ${Seq_write_log}    ${CHK_WORD}

SDCARD Sdio Bus Info Check
    SerialLibrary.Write Data    cat ${SDCARD_BUSINFO}${\n}
    Sleep    2
    ${sd_businfo_log}=    SerialLibrary.Read All Data    UTF-8
    #check bus clock    
    Run Keyword And Continue On Failure    Should Contain Any    ${sd_businfo_log}    208000000 Hz    200000000 Hz    #for IMX8mm
    #check spec. comply with SDR104
    Run Keyword And Continue On Failure    Should Contain    ${sd_businfo_log}    6 (sd uhs SDR104)
    #check singnal voltage 1.8
    Run Keyword And Continue On Failure    Should Contain    ${sd_businfo_log}    1 (1.80 V)

Emmc Sdio Bus Info Check
    ${_}    ${emmc_id}=    Identify MMC Or SD Card     #Only get eMMC ID return value
    ${EMMC_BUSINFO}=      Set Variable   /sys/kernel/debug/mmc${eMMC_ID}/ios
    SerialLibrary.Write Data    cat ${EMMC_BUSINFO}${\n}
    Sleep    2
    ${sd_businfo_log}=    SerialLibrary.Read All Data    UTF-8
    #check bus clock    
    Run Keyword And Continue On Failure    Should Contain    ${sd_businfo_log}    200000000 Hz
    #check spec. comply with SDR104
    Run Keyword And Continue On Failure    Should Contain    ${sd_businfo_log}    10 (mmc HS400 enhanced strobe)
    #check singnal voltage 1.8
    Run Keyword And Continue On Failure    Should Contain    ${sd_businfo_log}    1 (1.80 V)

Nvme Info checker And Dumper
    #SerialLibrary.Write Data    /usr/sbin/lspci${\n}
    SerialLibrary.Write Data    lspci${\n}   #For kernel 6.6
    Sleep    1
    ${nvme_chk_log}=    SerialLibrary.Read All Data    UTF-8
    Should Contain    ${nvme_chk_log}    Non-Volatile memory

    ${fetch_id}=    Get Regexp Matches    ${nvme_chk_log}g    ..+\\sNon-Volatile memory
    ${pcie_id}=    Strip String   @{fetch_id}    characters=Non-Volatile memory
    #SerialLibrary.Write Data    /usr/sbin/lspci -s ${pcie_id} -vvv${\n}
    SerialLibrary.Write Data    lspci -s ${pcie_id} -vvv${\n}   #For kernel 6.6
    Sleep    3     
    ${pcie_chk_log}=    SerialLibrary.Read All Data    UTF-8
    Log    ${pcie_chk_log}
    Should Contain   ${pcie_chk_log}    LnkSta:	Speed 5GT/s (ok), Width x1