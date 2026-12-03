BeforeDiscovery {
    $commandName = Split-Path ($PSCommandPath.Replace('.Tests.ps1','')) -Leaf
}
Describe "$commandName verify parameters" {
    BeforeDiscovery {
        [object[]]$knownParameters = 'TssSession', 'Id', 'Category'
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
        It "$commandName should set OutputType to Thycotic.PowerShell.Lists.Item[]" -TestCases $commandDetails {
            $_.OutputType.Name | Should -Be 'Thycotic.PowerShell.Lists.Item[]'
        }
    }
}
Describe "$commandName request" {
    It "<Name>" -TestCases @(
        @{ Name = 'sends the session Take'; Splat = @{}; Expected = 'https://127.0.0.1:1/api/v1/lists/abc/options?take=250' }
        @{ Name = 'joins Take and the uncategorized filter with &'; Splat = @{ Category = '' }; Expected = 'https://127.0.0.1:1/api/v1/lists/abc/options?take=250&filter.nullCategoryIsUncategorized=true' }
        @{ Name = 'joins Take and an escaped category filter with &'; Splat = @{ Category = 'Web & DB' }; Expected = 'https://127.0.0.1:1/api/v1/lists/abc/options?take=250&filter.category=Web%20%26%20DB' }
    ) {
        # Invoke-TssApi is a private binary cmdlet Pester cannot mock; port 1 refuses the call.
        $session = [Thycotic.PowerShell.Authentication.Session]@{ ApiUrl = 'https://127.0.0.1:1/api/v1'; AccessToken = 'x'; TokenType = 'bearer'; Take = 250 }
        $verbose = Get-TssListOption -TssSession $session -Id 'abc' @Splat -Verbose -ErrorAction SilentlyContinue -WarningAction SilentlyContinue 4>&1
        $verbose.Message | Should -Contain "Performing the operation GET $Expected"
    }
}