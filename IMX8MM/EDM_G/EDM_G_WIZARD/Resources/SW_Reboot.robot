*** Settings ***
Resource        ../Resources/Common_Params.robot

*** Variables ***
# Most of the variables are defined in Common_Params.robot

*** Keywords ***
Send Reboot command then Check Reboot State And Relogin
   SerialLibrary.Write Data    sudo reboot${\n}
   ${bootlog}=    SerialLibrary.Read Until     ${LOGIN_PROMPT} 
   Log        ${bootlog}
   ${is_login}=    Run Keyword And Return Status    Should Contain    ${bootlog}   ${LOGIN_PROMPT}
  
   
    IF    ${is_login} == $True
        SerialLibrary.Write Data    ${Debian_ACC}${\n}
        ${loginlog}=    SerialLibrary.Read Until    ${Debian_TERMINATOR}
        Run Keyword And Continue On Failure    Should Contain    ${loginlog}    ${Debian_TERMINATOR}
      
    ELSE
       
        Log    Fail to enter Login prompt
    END

    # Add buffer time to ensure the debian desktop is fully loaded
    Sleep    20
    


