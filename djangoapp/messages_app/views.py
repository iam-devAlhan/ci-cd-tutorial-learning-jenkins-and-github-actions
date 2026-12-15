from django.shortcuts import render, redirect
from django.db.utils import OperationalError
from django.db import connections
from django.views.decorators.http import require_http_methods
from django.http.response import JsonResponse
from .models import Message

# Create your views here.

@require_http_methods(["GET"])
def liveness_check_view(request):
    """
    Confirms that the Django application process is responding.
    Does not depend on database availability.
    """
    return JsonResponse(
        {"status": "alive"},
        status=200
    )

@require_http_methods(["GET"])
def health_check_view(request):
    try:
        connections["default"].cursor().execute("SELECT 1")
        return JsonResponse({"status": "healthy", "database": "ok"}, status=200)
    except OperationalError:
        return JsonResponse({"status": "unhealthy", "database": "unreachable"}, status=503)


@require_http_methods(["GET", "POST"])
def index(request):
    if request.method == 'POST':
        text = request.POST.get("message_text")
        if text:
            Message.objects.create(text=text)

        return redirect('index')

    all_messages = Message.objects.all().order_by('-created_at')
    context = {
        "messages": all_messages
    }
    
    return render(request=request, template_name='messages_app/index.html', context=context)
