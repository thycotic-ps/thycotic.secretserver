BeforeDiscovery {
    $commandName = Split-Path ($PSCommandPath.Replace('.Tests.ps1','')) -Leaf
}
Describe "$commandName verify parameters" {
    BeforeDiscovery {
        [object[]]$knownParameters = 'TssSession', 'SecretId'
        [object[]]$currentParams = ([Management.Automation.CommandMetaData]$ExecutionContext.SessionState.InvokeCommand.GetCommand($commandName,'Function')).Parameters.Keys
        [object[]]$commandDetails = [System.Management.Automation.CommandInfo]$ExecutionContext.SessionState.InvokeCommand.GetCommand($commandName,'Function')
        $unknownParameters = Compare-Object -ReferenceObject $knownParameters -DifferenceObject $currentParams -PassThru
    }
    Context "Verify parameters" -Foreach @{currentParams = $currentParams } {
        It "$commandName should contain <_> parameter" -TestCases $knownParameters {
            $_ -in $currentParams | Should -Be $true
        }
        It "$commandName should not contain parameter: <_>" -TestCases $unknownParameters {
            $_ | Should -BeNullOrEmpty
        }
    }
    Context "Command specific details" {
        It "$commandName should set OutputType to Thycotic.PowerShell.AccessRequests.Request[]" -TestCases $commandDetails {
            $_.OutputType.Name | Should -Be 'Thycotic.PowerShell.AccessRequests.Request[]'
        }
    }
}
Describe "$commandName request" {
    It "sends the session Take" {
        # Invoke-TssApi is a private binary cmdlet Pester cannot mock; port 1 refuses the call.
        $session = [Thycotic.PowerShell.Authentication.Session]@{ ApiUrl = 'https://127.0.0.1:1/api/v1'; AccessToken = 'x'; TokenType = 'bearer'; Take = 250 }
        $verbose = Get-TssSecretAccessRequestSecret -TssSession $session -SecretId 7 -Verbose -ErrorAction SilentlyContinue -WarningAction SilentlyContinue 4>&1
        $verbose.Message | Should -Contain 'Performing the operation GET https://127.0.0.1:1/api/v1/secret-access-requests/secrets/7?take=250'
    }
}
