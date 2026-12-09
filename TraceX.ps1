from pathlib import Path
p = Path("/mnt/data/TraceX.ps1")
s = p.read_text(encoding="utf-8-sig")

# Replace the sidebar categories with the exact category names used by CheesySSTool.
start = s.index("$Categories = @(")
end = s.index("\n)\n\n$Tools = @(", start) + 2
categories = r'''$Categories = @(
    [pscustomobject]@{ Name='Orbdiff'; Desc='Lokale Windows- en bestandsdiagnose'; Source='https://github.com/Orbdiff' }
    [pscustomobject]@{ Name='Spokwn'; Desc='Lokale systeem- en logdiagnose'; Source='https://github.com/spokwn' }
    [pscustomobject]@{ Name='Tonynoh'; Desc='Lokale applicatie- en Java-diagnose'; Source='https://github.com/MeowTonynoh' }
    [pscustomobject]@{ Name='Praiselily'; Desc='Windows-configuratie en lokale systeemcontroles'; Source='https://github.com/praiselily' }
    [pscustomobject]@{ Name='Others'; Desc='Overige lokale Windows-hulpmiddelen'; Source='https://learn.microsoft.com/powershell/' }
    [pscustomobject]@{ Name='Zimmerman'; Desc='Bestands- en systeeminformatie'; Source='https://ericzimmerman.github.io/' }
    [pscustomobject]@{ Name='NirSoft'; Desc='Windows-hulpprogramma’s en systeeminformatie'; Source='https://www.nirsoft.net/' }
    [pscustomobject]@{ Name='Dependencies'; Desc='Controle van Windows- en runtime-onderdelen'; Source='https://learn.microsoft.com/windows/' }
)'''
s = s[:start] + categories + s[end:]

# Match tool category keys to the exact sidebar names.
s = s.replace("Category='OrbDiff'", "Category='Orbdiff'")
s = s.replace("Category='PraiseLily'", "Category='Praiselily'")
s = s.replace("Category='Eric Zimmerman'", "Category='Zimmerman'")

# Remove the invented extra categories and put their safe built-in checks into existing tabs.
s = s.replace("Category='RedLotus'; Name='Defenderstatus'", "Category='Dependencies'; Name='Defenderstatus'")
s = s.replace("Category='RedLotus'; Name='Windows-update'", "Category='Dependencies'; Name='Windows-update'")
s = s.replace("Category='DetectAC'; Name='Actieve processen'", "Category='Others'; Name='Actieve processen'")
s = s.replace("Category='DetectAC'; Name='Geïnstalleerde programma’s'", "Category='Others'; Name='Geïnstalleerde programma’s'")
s = s.replace("Category='Scripts'; Name='PowerShell-uitvoering'", "Category='Dependencies'; Name='PowerShell-uitvoering'")
s = s.replace("Category='Scripts'; Name='Windows-omgeving'", "Category='Dependencies'; Name='Windows-omgeving'")

# Replace the old "Sources" names if they appeared in category descriptions elsewhere.
p.write_text(s, encoding="utf-8-sig")
print("Updated TraceX with the exact eight CheesySSTool category tabs.")
