<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.time.*,java.time.format.DateTimeFormatter,java.time.temporal.ChronoUnit,java.util.*,util.Html" %>
<%!
  static String grade(int m) { return m >= 90 ? "A+" : m >= 80 ? "A" : m >= 70 ? "B+" : m >= 60 ? "B" : "C"; }
  static String due(long d) { return d <= 0 ? "Due today" : d == 1 ? "Due tomorrow" : "In " + d + " days"; }
  static int num(Object o) { return o == null ? -1 : ((Number) o).intValue(); }
  static LocalDate day(Object o) { return ((java.sql.Date) o).toLocalDate(); }
%>
<%
  String name = Html.esc(session.getAttribute("fullName"));
  String initial = name.isEmpty() ? "?" : name.substring(0, 1).toUpperCase();
  Map<String, Object> cls = (Map<String, Object>) request.getAttribute("cls");
  List<Map<String, Object>> subjects = (List<Map<String, Object>>) request.getAttribute("subjects");
  List<Map<String, Object>> notices = (List<Map<String, Object>>) request.getAttribute("notices");
  List<Map<String, Object>> events = (List<Map<String, Object>>) request.getAttribute("events");
  List<Map<String, Object>> deadlines = (List<Map<String, Object>>) request.getAttribute("deadlines");
  String dbError = (String) request.getAttribute("dbError");

  LocalDate today = LocalDate.now();
  DateTimeFormatter fmt = DateTimeFormatter.ofPattern("d MMM", Locale.ENGLISH);

  int held = 0, attended = 0, marksSum = 0, graded = 0;
  for (Map<String, Object> s : subjects) {
    int m = num(s.get("marks"));
    if (m >= 0) { marksSum += m; graded++; }
    int h = num(s.get("held"));
    if (h > 0) { held += h; attended += num(s.get("attended")); }
  }
  int attPct = held > 0 ? Math.round(100f * attended / held) : -1;
  int avg = graded > 0 ? Math.round((float) marksSum / graded) : -1;
  String ringColor = attPct >= 0 && attPct < 75 ? "var(--err)" : "var(--blue)";
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>My dashboard | Student Management System</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,600;12..96,800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/dashboard.css">
</head>
<body>

<header>
  <div class="top">
    <div class="avatar" aria-hidden="true"><%= initial %></div>
    <div>
      <h1>Hi, <%= name %></h1>
      <small>Student<%= cls != null ? " &middot; " + Html.esc(cls.get("name")) : "" %> &middot; <%= today.format(DateTimeFormatter.ofPattern("EEEE, d MMMM", Locale.ENGLISH)) %></small>
    </div>
    <a class="signout" href="<%= request.getContextPath() %>/logout">Sign out</a>
  </div>
  <nav aria-label="Dashboard sections">
    <a href="#academics">Academics</a>
    <a href="#attendance">Attendance</a>
    <a href="#subjects">Subjects</a>
    <a href="#deadlines">Deadlines</a>
    <a href="#notices">Notices</a>
    <a href="#events">Events</a>
  </nav>
</header>

<main>
<% if (dbError != null) { %>
  <p class="flash" role="alert"><%= Html.esc(dbError) %></p>
<% } else if (cls == null) { %>
  <section class="card">
    <h2>You're not in a class yet</h2>
    <p class="empty">Ask your teacher to add your username, <strong><%= Html.esc(session.getAttribute("user")) %></strong>, to their class. Your marks, attendance and deadlines will show here after that.</p>
  </section>
<% } else { %>

  <div class="stats">
    <div class="stat"><b><%= avg < 0 ? "&ndash;" : avg + "%" %></b><span>Average marks</span></div>
    <div class="stat <%= attPct >= 0 && attPct < 75 ? "warn" : "" %>"><b><%= attPct < 0 ? "&ndash;" : attPct + "%" %></b><span>Attendance<%= attPct >= 0 && attPct < 75 ? " (below 75%)" : "" %></span></div>
    <div class="stat"><b><%= deadlines.size() %></b><span>Deadlines coming up</span></div>
    <div class="stat">
      <% if (events.isEmpty()) { %><b>&ndash;</b><span>No upcoming events</span>
      <% } else { %><b><%= ChronoUnit.DAYS.between(today, day(events.get(0).get("eventDate"))) %> days</b><span>to <%= Html.esc(events.get(0).get("title")) %></span><% } %>
    </div>
  </div>

  <div class="grid">

    <section class="card wide" id="academics">
      <h2>Academics</h2>
      <% if (subjects.isEmpty()) { %><p class="empty">No subjects have been added yet.</p><% } %>
      <% for (Map<String, Object> s : subjects) { int m = num(s.get("marks")); %>
      <div class="row">
        <div class="grow">
          <strong><%= Html.esc(s.get("name")) %></strong>
          <% if (m >= 0) { %><div class="bar" role="img" aria-label="<%= m %> out of 100"><i data-w="<%= m %>"></i></div>
          <% } else { %><small>Not graded yet</small><% } %>
        </div>
        <% if (m >= 0) { %><span class="pct"><%= m %>/100</span><span class="pill"><%= grade(m) %></span>
        <% } else { %><span class="pill">&ndash;</span><% } %>
      </div>
      <% } %>
    </section>

    <section class="card" id="attendance">
      <h2>Attendance</h2>
      <% if (attPct < 0) { %><p class="empty">No attendance has been recorded yet.</p><% } else { %>
      <div class="att-top">
        <div class="ring" data-p="<%= attPct %>" data-color="<%= ringColor %>" role="img" aria-label="Overall attendance <%= attPct %> percent"><div><%= attPct %>%</div></div>
        <p>You attended <%= attended %> of <%= held %> classes. Keep each subject at 75% or above.</p>
      </div>
      <% for (Map<String, Object> s : subjects) {
           int h = num(s.get("held")); if (h <= 0) continue;
           int p = Math.round(100f * num(s.get("attended")) / h); boolean low = p < 75; %>
      <div class="row">
        <div class="grow">
          <strong><%= Html.esc(s.get("name")) %></strong>
          <div class="bar <%= low ? "low" : "" %>"><i data-w="<%= p %>"></i></div>
        </div>
        <span class="pct <%= low ? "low" : "" %>"><%= p %>%</span>
      </div>
      <% } } %>
    </section>

    <section class="card" id="deadlines">
      <h2>Deadlines</h2>
      <% if (deadlines.isEmpty()) { %><p class="empty">Nothing due. Enjoy the break.</p><% } %>
      <% for (Map<String, Object> d : deadlines) { LocalDate dt = day(d.get("dueDate")); long n = ChronoUnit.DAYS.between(today, dt); %>
      <div class="row">
        <div class="grow">
          <strong><%= Html.esc(d.get("title")) %></strong>
          <small><%= d.get("code") == null ? "General" : Html.esc(d.get("code")) %> &middot; <%= dt.format(fmt) %></small>
        </div>
        <span class="pill <%= n <= 2 ? "soon" : "" %>"><%= due(n) %></span>
      </div>
      <% } %>
    </section>

    <section class="card wide" id="subjects">
      <h2>Subjects</h2>
      <% if (subjects.isEmpty()) { %><p class="empty">No subjects have been added yet.</p><% } %>
      <div class="subj">
        <% for (Map<String, Object> s : subjects) { %>
        <div>
          <small><%= Html.esc(s.get("code")) %> &middot; <%= Html.esc(s.get("credits")) %> credits</small>
          <b><%= Html.esc(s.get("name")) %></b>
          <small><%= Html.esc(cls.get("teacher")) %></small>
        </div>
        <% } %>
      </div>
    </section>

    <section class="card" id="notices">
      <h2>Notices</h2>
      <% if (notices.isEmpty()) { %><p class="empty">No notices yet.</p><% } %>
      <% for (Map<String, Object> n : notices) { %>
      <div class="row">
        <div class="grow">
          <strong><%= Html.esc(n.get("title")) %></strong>
          <small><%= Html.esc(n.get("body")) %></small>
        </div>
        <span class="pill"><%= ((java.sql.Timestamp) n.get("createdAt")).toLocalDateTime().toLocalDate().format(fmt) %></span>
      </div>
      <% } %>
    </section>

    <section class="card" id="events">
      <h2>Events</h2>
      <% if (events.isEmpty()) { %><p class="empty">No upcoming events.</p><% } %>
      <% for (Map<String, Object> e : events) { LocalDate dt = day(e.get("eventDate")); %>
      <div class="row">
        <div class="date"><%= dt.getDayOfMonth() %><small><%= dt.format(DateTimeFormatter.ofPattern("MMM", Locale.ENGLISH)) %></small></div>
        <div class="grow">
          <strong><%= Html.esc(e.get("title")) %></strong>
          <small><%= Html.esc(e.get("place")) %></small>
        </div>
      </div>
      <% } %>
    </section>

  </div>
<% } %>
</main>

<footer>Student Management System</footer>
<script>
  document.querySelectorAll('[data-w]').forEach(function (e) {
    e.style.width = e.getAttribute('data-w') + '%';
  });
  var ring = document.querySelector('.ring');
  if (ring) {
    ring.style.background = 'conic-gradient(' + ring.getAttribute('data-color') + ' ' +
      ring.getAttribute('data-p') + '%, #ECEAE0 0)';
  }
</script>
</body>
</html>
