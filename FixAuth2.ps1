$map = @{
    "DeleteAcademicYearCommand.cs" = "AcademicYear.Delete"
    "RestoreAcademicYearCommand.cs" = "AcademicYear.Update"
    "GetAcademicYearByIdQuery.cs" = "AcademicYear.View"
    "GetAcademicYearsQuery.cs" = "AcademicYear.View"
    "DeleteClassRoomCommand.cs" = "ClassRoom.Delete"
    "RestoreClassRoomCommand.cs" = "ClassRoom.Update"
    "GetClassRoomByIdQuery.cs" = "ClassRoom.View"
    "GetClassRoomsQuery.cs" = "ClassRoom.View"
    "DeleteSectionCommand.cs" = "Section.Delete"
    "RestoreSectionCommand.cs" = "Section.Update"
    "GetSectionByIdQuery.cs" = "Section.View"
    "DeleteStudentCommand.cs" = "Student.Delete"
    "RestoreStudentCommand.cs" = "Student.Update"
    "GetStudentByIdQuery.cs" = "Student.View"
    "GetStudentsExportQuery.cs" = "Student.View"
}

$files = Get-ChildItem -Path d:\Classivo\Classivo-Backend\src\Classivo.Application -Recurse -Filter *.cs | Where-Object { $map.ContainsKey($_.Name) }

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $perm = $map[$file.Name]
    
    if ($content -notmatch 'using Classivo\.Application\.Common\.Authorization;') {
        $content = $content -replace 'using Classivo\.Application\.Common\.Contracts;', "using Classivo.Application.Common.Contracts;`r`nusing Classivo.Application.Common.Authorization;`r`nusing System.Collections.Generic;"
    }
    
    $content = $content -replace ';\s*$', "`r`n{`r`n    public IReadOnlyCollection<string> RequiredPermissions => new[] { `"$perm`" };`r`n}"
    
    Set-Content -Path $file.FullName -Value $content
    Write-Host "Fixed $($file.Name)"
}
