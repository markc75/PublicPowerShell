#########################################
#
#  This script connects to Entra and generates a csv of all groups and group member names
#
#  Last Updated:  20251119
#
#########################################


Import-Module Az
Connect-AzAccount

$outputFile = "GroupMembersDetailed.csv"
"GroupName,GroupId,GroupType,MemberName,MemberId,MemberEmail" | Out-File $outputFile

$groups = Get-AzADGroup

foreach ($group in $groups) {
    Write-Host "Processing $($group.DisplayName)"
    $groupName = $group.DisplayName
    $groupId = $group.Id
    $groupType = if ($group.SecurityEnabled) { "Security" } else { "Microsoft 365" }

    $members = Get-AzADGroupMember -GroupObjectId $groupId

    if ($members.Count -gt 0) {
        foreach ($member in $members) {
            "$groupName,$groupId,$groupType,$($member.DisplayName),$($member.Id),$($member.Mail)" | Out-File $outputFile -Append
        }
    } else {
        "$groupName,$groupId,$groupType,NoMembers,NoMembers,NoEmail" | Out-File $outputFile -Append
    }
}

Write-Host "Export completed: $outputFile"
