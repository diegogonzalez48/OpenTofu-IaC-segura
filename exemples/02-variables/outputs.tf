output "servidors_per_so" {
  description = "Noms de servidor agrupats per sistema operatiu."
  value       = local.per_so
}

output "memoria_total_mib" {
  description = "Suma de la memòria demanada (per comprovar que cap al servidor de virtualització)."
  value       = sum([for s in values(var.servidors) : s.memoria])
}

output "etiquetes" {
  value = local.etiquetes_comunes
}

output "te_contrasenya" {
  description = "Mostra SI hi ha contrasenya, mai quina és."
  # Comparar un valor sensible dona un resultat sensible. Aquí és segur treure la marca
  # perquè només revela si existeix (true/false), no el contingut. Pensa-ho sempre abans de fer-ho.
  value = nonsensitive(var.contrasenya_inicial != null)
}
