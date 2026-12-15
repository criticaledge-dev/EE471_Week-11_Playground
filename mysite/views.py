from django.http import JsonResponse
from django.views.decorators.http import require_GET


@require_GET
def hello(request):
    name = request.GET.get("name")
    if not name or not name.strip():
        return JsonResponse({"error": "name is required"}, status=400)
    return JsonResponse({"message": f"Hello, {name}!"})
