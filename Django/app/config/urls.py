from django.contrib import admin
from django.urls import path

from .views import dashboard, liveness, readiness

urlpatterns = [
    path("", dashboard, name="dashboard"),
    path("health/", liveness, name="liveness"),
    path("ready/", readiness, name="readiness"),
    path("admin/", admin.site.urls),
]
