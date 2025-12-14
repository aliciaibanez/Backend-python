import datetime
from django.shortcuts import render



def inicio(request):
    return render(request, 'inicio.html')
 
def destino(request):
    nombre = request.GET.get('nombre', 'Invitado')
    fecha_nac = request.GET.get('fecha_nac', 'Matusalen')
    apellidos = request.GET.get('apellidos', 'Invitado2')
    ciudad = request.GET.get('ciudad', 'Nunca Jamás')
    titulo = 'Datos introducidos'
    ahora =datetime.datetime.today()
    fecha = ahora.date().strftime('%d/%m/%Y')
    hora = ahora.time().strftime('%H:%M')
    contexto = {'nombre_usuario': nombre,
    'apellido_usuario': apellidos,
    'fecha_nacimiento' : fecha_nac,
    'ciudad_nacimiento' : ciudad,
    'fecha_actual': fecha,
    'hora_actual': hora,
    'titulo' : titulo}
    return render(request, 'TallerPost/destino.html', contexto)