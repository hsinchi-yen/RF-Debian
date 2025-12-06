=========================================================================
 Copyright 2025 Technexion Ltd.
 Robot file name       : OS_Image_Download_From_Selenium.robot
 Author            : Raymond
 Date created      : 20250805
=========================================================================
Revised Date    20250805    raymond_chien
...    Using Python Library "JenkinsImgLoad.py" by Selenium Chrome WebDriver for automated downloads
...    Added keyword: Download Jenkins Image From Selenium , pass variable to python 
Method: to input the link for Jenkins as variable format and call the keyword 
Note: IMX6 should set {Platform} and {Base} in Common_Params.robot , other platform only set {Platform}

*** Settings ***
Library    SSHLibrary
Library    OperatingSystem
Library    Collections
Library    SeleniumLibrary
Library    BuiltIn


Resource    ../Resources/Common_Params.robot
*** Variables ***
${BROWSER}         chrome

# Jenkins URL followed RD release link and copied it until ID  
${JENKINS_URL}     http://10.88.88.10:8080/view/ubuntu-debian/job/debian-12_v25.06_6.6.y/6
${JENKINS_USER}    lance_yen    
${JENKINS_PASS}    TNonez1021
${Platform}    edm-g-imx8mp        # The name should be same as Jenkins link 
${Base}    None
${DOWNLOAD_PATH}   ./Images


#Platform Name guidance (axon-imx8mp,edm-g-imx8mp,edm-imx6) 
#Base Name guidance (edm-imx6 has 3 types of base, fairy/tc0700/tc1000) , other platform set to "None" so far

*** Keywords ***

Download Jenkins Image From Selenium
# Call the Python function `get_jenkins_artifacts()` from the JenkinsImgLoad module
# This uses Python's __import__ to load the module dynamically
# Robot Framework variables (like ${JENKINS_URL}) are passed as strings
# Note: True here is passed as a string, not a real boolean — use just True without quotes if needed
# The result will be a Python dictionary returned to ${result}
    Purge Existing Images    ${DOWNLOAD_PATH}
    ${result}=    Load Jenkins Image    
    ...    ${JENKINS_URL}    
    ...    ${JENKINS_USER}    
    ...    ${JENKINS_PASS}    
    ...    ${PLATFORM}    
    ...    ${BASE}    
    ...    True    #headless mode means no GUI 
    ...    ${DOWNLOAD_PATH}
    Should Be True    ${result['success']}
    #Log To Console    bz2 file = ${result['bz2']}
    #Log To Console    bmap file = ${result['bmap']}
    ${html}=    OperatingSystem.Get File    ${DOWNLOAD_PATH}/Image_Report.html
    Log    ${html}    html=True



# Create Directory If Not Exists
#     [Arguments]    ${directory_path}
#     ${dir_exists}=    Run Keyword And Return Status    OperatingSystem.Directory Should Exist    ${directory_path}
#     Run Keyword If    not ${dir_exists}    OperatingSystem.Create Directory    ${directory_path}

# Create Filename Log
#     [Documentation]    This keyword creates a log entry for the specified file name.
#     [Arguments]    ${file_name}
#     Create File    ${file_name}
#     Log    Created file: ${file_name}


Purge Existing Images
    [Arguments]    ${directory_path}
    [Documentation]    This keyword is used to purge existing images in the specified directory.
    #Check if the directory exists
    ${dir_exists}=    Run Keyword And Return Status    OperatingSystem.Directory Should Exist    ${directory_path}
    Run Keyword If    ${dir_exists}    OperatingSystem.Remove Files    ${directory_path}/*    recursive=True
    Log    Purged existing images in ${directory_path}

