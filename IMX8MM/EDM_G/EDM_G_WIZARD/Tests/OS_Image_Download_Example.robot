*** Settings ***
Resource    ../Resources/OS_Image_Download.robot

*** Test Cases ***
Download Image Using Web Path - Default
    [Documentation]    Download image using the default Jenkins web path
    Download Image From Remote Server Using SCP

Download Image Using Web Path - Custom
    [Documentation]    Download image using a custom Jenkins web path
    ${custom_web_path}=    Set Variable    /view/yocto/job/yocto-scarthgap_6.6.y-nightly/230/artifact/build-edm-g-imx8mp-wb-hdmi/tmp/deploy/images/edm-g-imx8mp
    Download Image From Remote Server Using SCP    ${custom_web_path}

Download Image Using Command Line Variable
    [Documentation]    Download image using a web path passed from command line
    # This can be run with: robot -v JENKINS_WEB_PATH:/view/yocto/job/... test_file.robot
    Download Image From Remote Server Using SCP    ${JENKINS_WEB_PATH}
