import datetime
from django.shortcuts import render

def inicio(request):
    return render(request, 'TallerPost/inicio.html')

def destino(request):
    contexto = {}
    
    if request.method == 'GET':
        nombre = request.GET.get('nombre', '')
        fecha_nac = request.GET.get('fecha_nac', '')
        apellidos = request.GET.get('apellidos', '')
        ciudad = request.GET.get('ciudad', '')
        
        contexto.update({
            'metodo': 'GET',
            'nombre': nombre,
            'apellidos': apellidos,
            'fecha_nac': fecha_nac,
            'ciudad': ciudad,
        })
    
    elif request.method == 'POST':
        nombre = request.POST.get('nombre', '')
        fecha_nac = request.POST.get('fecha_nac', '')
        apellidos = request.POST.get('apellidos', '')
        ciudad = request.POST.get('ciudad', '')
        
        contexto.update({
            'metodo': 'POST',
            'nombre': nombre,
            'apellidos': apellidos,
            'fecha_nac': fecha_nac,
            'ciudad': ciudad,
        })
    
    ahora = datetime.datetime.today()
    contexto.update({
        'fecha_actual': ahora.date().strftime('%d/%m/%Y'),
        'hora_actual': ahora.time().strftime('%H:%M')
    })
    
    return render(request, 'TallerPost/destino.html', contexto)