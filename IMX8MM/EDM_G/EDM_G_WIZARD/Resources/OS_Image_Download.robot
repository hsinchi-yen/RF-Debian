=========================================================================
 Copyright 2025 Technexion Ltd.
 Robot file name       : OS_Image_Download.robot
 Author            : Lance
 Date created      : 20250702
=========================================================================

*** Settings ***
Library    SSHLibrary
Library    OperatingSystem
Library    Collections
Library    SeleniumLibrary

Resource    ../Resources/Common_Params.robot
*** Variables ***
#Jenkins host and credentials - start
#This variable is used to set the Jenkins host and credentials
${JENKINS_HOST}    10.88.88.10
${USERNAME}    admin    
#The \= escaping is necessary to handle the '=' character in the password
${PASSWORD}    password\=TN
#Jenkins host and credentials - End

#Remote image path parameters
#Jenkins web path : /view/yocto/job/yocto-scarthgap_6.6.y-nightly/226/artifact/build-edm-g-imx8mp-wb-hdmi/tmp/deploy/images/edm-g-imx8mp

#path conversion description: 
#${OS_VERSION_CLASSIFIER}=  yocto-scarthgap_6.6.y-nightly/builds
#yocto-scarthgap_6.6.y-nightly    to     yocto-scarthgap_6.6.y-nightly/builds

#${ARCHIVE_PATH}=    archive/build-edm-g-imx8mp-wb-hdmi/tmp/deploy/images/edm-g-imx8mp
#artifact/build-edm-g-imx8mp-wb-hdmi/tmp/deploy/images/edm-g-imx8mp/ to archive/build-edm-g-imx8mp-wb-hdmi/tmp/deploy/images/edm-g-imx8mp
${REMOTE_MAIN_SOURCE_PATH}    jenkins_home/jobs

#OS version classifier - system dependent
${OS_VERSION_CLASSIFIER}    debian-12_v25.06_6.6.y/builds

#This variable can be passed via external command line argument
${BUILD_ID}    6

#Archive path where the images are stored - this is vary from the target board you tested
${ARCHIVE_PATH}    archive/edm-g-imx8mm
${DOWNLOAD_PATH}   ./Images


*** Keywords ***

Download Image From Remote Server Using SCP
    [Documentation]    Template test case to download an image from remote server using SCP
    Purge Existing Images    ${DOWNLOAD_PATH}
    Create Directory If Not Exists    ${DOWNLOAD_PATH}
    Create Filename Log    ${DOWNLOAD_PATH}/download_image.log
    
    Open Connection    ${JENKINS_HOST}
    Login    ${USERNAME}    ${PASSWORD}

    # ${remote_md5_file_path}    ${image_image_file_name}=    Find The Target Remote Image File    ${BUILD_ID}    md5sum
    # ${local_md5_file_path}=    Set Variable    ${DOWNLOAD_PATH}/${image_image_file_name}
    # #write file name to log
    # Append To File    ${DOWNLOAD_PATH}/download_image.log    md5checksum : ${image_image_file_name}${\n}

    # SSHLibrary.Get File    ${remote_md5_file_path}    ${local_md5_file_path}
    # Log    Successfully downloaded MD5 file to ${local_md5_file_path}

    #Get the remote file path using the Find The Target Remote Image File keyword
    ${remote_bmap_file_path}    ${image_bmap_file_name}=    Find The Target Remote Image File    ${BUILD_ID}    bmap
    #${local_bmap_file_path}=    Set Variable    ${DOWNLOAD_PATH}/${TEST_IMAGE_BMAP} 
    ${local_bmap_file_path}=    Set Variable    ${DOWNLOAD_PATH}/${image_bmap_file_name}

    Append To File    ${DOWNLOAD_PATH}/download_image.log    bmapfile : ${image_bmap_file_name}${\n}

    SSHLibrary.Get File    ${remote_bmap_file_path}    ${local_bmap_file_path}
    Log    Successfully downloaded BMAP file to ${local_bmap_file_path}

    ${remote_image_file_path}    ${image_image_file_name}=    Find The Target Remote Image File    ${BUILD_ID}    bz2
    #${local_image_file_path}=    Set Variable    ${DOWNLOAD_PATH}/${TEST_IMAGE}
    ${local_image_file_path}=    Set Variable    ${DOWNLOAD_PATH}/${image_image_file_name}
    Append To File    ${DOWNLOAD_PATH}/download_image.log    imagefile : ${image_image_file_name}${\n}

    SSHLibrary.Get File    ${remote_image_file_path}    ${local_image_file_path}
    Log    Successfully downloaded image file to ${local_image_file_path}

    #This section is commented out as it is not used in the current implementation
    #Set Suite Variables for the downloaded files is intentional to fix the path for the test cases
    #${TEST_IMAGE_BMAP}    Set Suite Variable    ${TEST_IMAGE_BMAP}    Images/${TEST_IMAGE_BMAP}
    #${TEST_IMAGE}    Set Suite Variable    ${TEST_IMAGE}    Images/${TEST_IMAGE}
    #${TEST_IMAGE_MD5}    Set Suite Variable    ${TEST_IMAGE_MD5}    Images/${local_image_file_path}
    #Close Connection

Create Directory If Not Exists
    [Arguments]    ${directory_path}
    ${dir_exists}=    Run Keyword And Return Status    OperatingSystem.Directory Should Exist    ${directory_path}
    Run Keyword If    not ${dir_exists}    OperatingSystem.Create Directory    ${directory_path}

Create Filename Log
    [Documentation]    This keyword creates a log entry for the specified file name.
    [Arguments]    ${file_name}
    Create File    ${file_name}
    Log    Created file: ${file_name}

Find The Target Remote Image File
    #Given a build ID and file format, this keyword finds the target remote image file.
    [Arguments]    ${build_id}    ${file_format}
    [Documentation]    This keyword is used to find the target remote image file.
    #Set the client configuration for expected output prompt
    Set Client Configuration    prompt=admin@tn-jenkins:~$

    ${remote_image_path}=    Set Variable    ${REMOTE_MAIN_SOURCE_PATH}/${OS_VERSION_CLASSIFIER}/${build_id}/${ARCHIVE_PATH}
    Log    Remote image path: ${remote_image_path}
    SSHLibrary.Write    find ${remote_image_path} -type f -name "*.${file_format}"
    ${output}=    SSHLibrary.Read Until Prompt
    Log    message:${output}
    #fetch the image file name from the output
    ${full_path_image_file_name}=    Set Variable    ${output.splitlines()[0].strip()}
    #Log    Image file name: ${full_path_image_file_name}
    #get the file name without the path
    ${image_file_name}=    Set Variable    ${full_path_image_file_name.split('/')[-1]}
    Log    Image file name without path: ${image_file_name}
    #Close Connection
    RETURN    ${full_path_image_file_name}    ${image_file_name}

Purge Existing Images
    [Arguments]    ${directory_path}
    [Documentation]    This keyword is used to purge existing images in the specified directory.
    #Check if the directory exists
    ${dir_exists}=    Run Keyword And Return Status    OperatingSystem.Directory Should Exist    ${directory_path}
    Run Keyword If    ${dir_exists}    OperatingSystem.Remove Files    ${directory_path}/*    recursive=True
    Log    Purged existing images in ${directory_path}

