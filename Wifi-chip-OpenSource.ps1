#Apache 2.0 License below
<#Copyright 2026 Andrew J. Thompson

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License. #>




<# Summary: Powershell code to check if computer wi-fi connector is working,
if not, it turns on the wifi chip manually and reports if it was succesful or not.
If not, it prints a failure message and opens device manager (windows) #>
#Tip: to find the name of your computer's wifi chip, go to task manager (windows) or system infomation utility (apple)

#Code that checks for admin control prilivages before running rest of code
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

#Windows forms implemantation
Add-Type -AssemblyName PresentationFramework


#Saves device info to a variable
$Wi_fi_chip = Get-PnpDevice -FriendlyName "(Insert wifi chip name here)"


if ($Wi_fi_chip.Status -eq "OK"){ #checks to see if wifi chip is on if it sends a an "OK" status message
   Write-Output "internet connector works"
   #Windows popup message
   [System.Windows.MessageBox]::Show("Internet connector works","Message","Ok","Information")
}
else{
   <#Turns on wi-fi chip if 
   it dosen't receive a signal saying that its on. #>
   Write-Output  "Internet connector dosen't work... trying device now"
   Get-PnpDevice -FriendlyName "(Insert wifi chip name here)" | Enable-PnpDevice -Confirm:$true
   Start-Sleep -Seconds 8 #makes the program wait a bit before trying the "Status" check again
 If ($Wi_fi_chip.Status -eq "OK"){ #Second wifi chip status check
   Write-Output "Internet is back up and running :)"
   [System.Windows.MessageBox]::Show("Internet is back up and running :)","Confirmation message","Ok","Information")
 }
 else { <#opens device manager to allow user to try 
   turning it on themselves#>
   Write-Output "...go to Device manager" #debug message
   [System.Windows.MessageBox]::Show("Wifi chip reboot unsecussful. Opening device manager","error message","Ok","Error")
   Start-Process devmgmt.msc #devmgmt.msc opens up device manager for windows, for other os systems use their app/program name here.
 }
}



