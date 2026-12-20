import django
from django.db import connection, DatabaseError
from django.http import HttpResponse


def dashboard(request):
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT current_database(), version()")
            database, version = cursor.fetchone()
        status = "Connected"
        color = "#4ade80"
        response_code = 200
    except DatabaseError:
        database = "Unavailable"
        version = "Unavailable"
        status = "Disconnected"
        color = "#f87171"
        response_code = 503

    return HttpResponse(f"""
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>GoIT DevOps | Kubernetes</title>
        <style>
            body {{
                background: #0b1120;
                color: #f1f5f9;
                font-family: Arial, sans-serif;
                display: grid;
                place-items: center;
                min-height: 100vh;
                margin: 0;
            }}
            main {{
                background: #162033;
                border: 1px solid #334155;
                border-radius: 18px;
                padding: 36px;
                width: min(500px, 75vw);
            }}
            h1 {{ margin: 10px 0; }}
            small {{ color: #60a5fa; letter-spacing: 2px; }}
            p {{ color: #94a3b8; }}
            section {{
                display: flex;
                justify-content: space-between;
                padding: 16px 0;
                border-bottom: 1px solid #334155;
            }}
            strong {{ color: #4ade80; }}
            footer {{
                margin-top: 24px;
                color: #94a3b8;
                font-size: 13px;
            }}
        </style>
    </head>
    <body>
        <main>
            <small>GOIT / DEVOPS / FINAL PROJECT</small>
            <h1>DevOps Dashboard</h1>
            <p>Amazon EKS · PostgreSQL RDS · GitOps</p>
            <section>Django <strong>{django.get_version()}</strong></section>
            <section>PostgreSQL <strong style="color:{color}">{status}</strong></section>
            <section>Database <strong>{database}</strong></section>
            <section>Database version <strong>{" ".join(version.split()[:2])}</strong></section>
            <footer>Oleg Sovetovs · AWS DevOps Final Project</footer>
        </main>
    </body>
    </html>
    """, status=response_code)


def liveness(request):
    return HttpResponse("OK", status=200)


def readiness(request):
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            cursor.fetchone()

        return HttpResponse("READY", status=200)

    except DatabaseError:
        return HttpResponse("DATABASE UNAVAILABLE", status=503)
