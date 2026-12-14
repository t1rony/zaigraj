import firebase_admin
from firebase_admin import credentials, firestore
from datetime import date, timedelta


cred = credentials.Certificate("/home/ivyuw/Documents/keys/zaigraj-firebase-adminsdk-fbsvc-557d4e1a97.json")

firebase_admin.initialize_app(cred)

db = firestore.client()

WEEKDAYS = [1, 2, 3, 4, 5]
WEEKENDS = [6, 7]
EVERY_DAY = list(range(1, 8))
ALL_HOURS = list(range(24))

# Sport, number of courts, players, opening, closing, price in cents
SPORTS = [
    ("tenis",     3, 4, 8, 22, 1500),
    ("padel",     2, 4, 10, 22, 2400),
    ("squash",    2, 2, 9, 21, 1200),
    ("badminton", 2, 4, 8, 20, 1000),
]


def generate_courts():
    for sport, count, players, opening, closing, price in SPORTS:
        for i in range(1, count + 1):
            court_id = f"{sport}_{i}"

            court = db.collection("tereni").document(court_id)

            court.set({
                "ime": f"{sport.capitalize()} {i}",
                "sport": sport,
                "igralci": players,
                "aktiven": court_id != "badminton_2",
                "ustvarjeno": firestore.SERVER_TIMESTAMP,
                "delovniCas": [
                    {
                        "cena": price,
                        "dnevi": WEEKDAYS,
                        "odpiranje": opening,
                        "zapiranje": closing,
                    },
                    {
                        "cena": price + 500,
                        "dnevi": WEEKENDS,
                        "odpiranje": 10,
                        "zapiranje": 20,
                    },
                ],
            })

            print(f"Created court: {court_id}")


def create_closure(
        court_id,
        closure_id,
        ure,
        razlog=None,
        datum=None,
        dnevi=None
):
    if datum is None and not dnevi:
        raise ValueError("Recurring closure requires weekdays")

    if datum is not None and dnevi:
        raise ValueError("One-time closure cannot have weekdays")

    closure = {
        "tip": "ponavljajoca" if datum is None else "enkratna",
        "datum": datum.isoformat() if datum is not None else None,
        "dnevi": dnevi if dnevi is not None else [],
        "ure": list(ure),
        "razlog": razlog,
    }

    db.collection("tereni") \
        .document(court_id) \
        .collection("zapore") \
        .document(closure_id) \
        .set(closure)

    print(f"Created closure: {court_id}/{closure_id}")


def generate_closures():
    today = date.today()

    # Recurring daily lunch break
    create_closure(
        court_id="tenis_1",
        closure_id="odmor",
        dnevi=EVERY_DAY,
        ure=[12],
        razlog="Odmor",
    )

    # Recurring weekday maintenance
    create_closure(
        court_id="tenis_2",
        closure_id="ciscenje",
        dnevi=WEEKDAYS,
        ure=[8, 9],
        razlog="Čiščenje igrišča",
    )

    # Closed every Monday
    create_closure(
        court_id="squash_1",
        closure_id="ponedeljek",
        dnevi=[1],
        ure=ALL_HOURS,
        razlog="Zaprto ob ponedeljkih",
    )

    # One-time maintenance
    create_closure(
        court_id="padel_1",
        closure_id="vzdrzevanje",
        datum=today + timedelta(days=2),
        ure=range(10, 14),
        razlog="Vzdrževanje",
    )

    # Another closure on the same court and date
    create_closure(
        court_id="padel_1",
        closure_id="dogodek",
        datum=today + timedelta(days=2),
        ure=range(16, 19),
        razlog="Zasebni dogodek",
    )

    # Entire day unavailable
    create_closure(
        court_id="badminton_1",
        closure_id="zaprto",
        datum=today + timedelta(days=4),
        ure=ALL_HOURS,
        razlog="Zaprto",
    )

    # Recurring weekend event
    create_closure(
        court_id="padel_2",
        closure_id="trening",
        dnevi=WEEKENDS,
        ure=range(10, 12),
        razlog="Skupinski trening",
    )


if __name__ == "__main__":
    print(f"Firebase project: {firebase_admin.get_app().project_id}")

    if input("Generate test data? [y/N]: ").lower() != "y":
        raise SystemExit("Cancelled.")

    generate_courts()
    generate_closures()

    print("\nFinished generating test data.")