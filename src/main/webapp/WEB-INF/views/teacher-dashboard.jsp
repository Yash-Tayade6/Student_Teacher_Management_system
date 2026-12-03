<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.time.*,java.time.format.DateTimeFormatter,java.time.temporal.ChronoUnit,java.util.*,util.Html" %>
<%!
  static long id(Object o) { return ((Number) o).longValue(); }
  static String hid(String n, Object v) { return "<input type=\"hidden\" name=\"" + n + "\" value=\"" + Html.esc(v) + "\">"; }
  /** A small "Remove" button that posts an action back to the teacher page. */
  static String remove(String ctx, long classId, String action, String... kv) {
    StringBuilder b = new StringBuilder("<form method=\"post\" action=\"" + ctx + "/teacher\" class=\"inline\" onsubmit=\"return confirm('Remove this?')\">");
    b.append(hid("action", action)).append(hid("classId", classId));
    for (int i = 0; i + 1 < kv.length; i += 2) b.append(hid(kv[i], kv[i + 1]));
    return b.append("<button class=\"btn2 ghost\" type=\"submit\">Remove</button></form>").toString();
  }
  static LocalDate day(Object o) { return ((java.sql.Date) o).toLocalDate(); }
%>
<%
  String ctx = request.getContextPath();
  String name = Html.esc(session.getAttribute("fullName"));
  String initial = name.isEmpty() ? "?" : name.substring(0, 1).toUpperCase();
  List<Map<String, Object>> classes = (List<Map<String, Object>>) request.getAttribute("classes");
  Map<String, Object> current = (Map<String, Object>) request.getAttribute("current");
  List<Map<String, Object>> students = (List<Map<String, Object>>) request.getAttribute("students");
  List<Map<String, Object>> unassigned = (List<Map<String, Object>>) request.getAttribute("unassigned");
  List<Map<String, Object>> subjects = (List<Map<String, Object>>) request.getAttribute("subjects");
  Map<String, Object> subject = (Map<String, Object>) request.getAttribute("subject");
  List<Map<String, Object>> results = (List<Map<String, Object>>) request.getAttribute("results");
  List<Map<String, Object>> notices = (List<Map<String, Object>>) request.getAttribute("notices");
  List<Map<String, Object>> events = (List<Map<String, Object>>) request.getAttribute("events");
  List<Map<String, Object>> deadlines = (List<Map<String, Object>>) request.getAttribute("deadlines");
  String flash = (String) request.getAttribute("flash");
  long cid = current == null ? -1 : id(current.get("id"));
  long sid = subject == null ? -1 : id(subject.get("id"));
  LocalDate today = LocalDate.now();
  DateTimeFormatter fmt = DateTimeFormatter.ofPattern("d MMM", Locale.ENGLISH);
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Teacher dashboard | Student Management System</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,600;12..96,800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="<%= ctx %>/css/dashboard.css">
</head>
<body>

<header>
  <div class="top">
    <div class="avatar" aria-hidden="true"><%= initial %></div>
    <div>
      <h1>Hi, <%= name %></h1>
      <small>Teacher<%= current != null ? " &middot; " + Html.esc(current.get("name")) : "" %></small>
    </div>
    <a class="signout" href="<%= ctx %>/logout">Sign out</a>
  </div>
  <nav aria-label="Your classes">
    <% for (Map<String, Object> c : classes) { %>
      <a href="<%= ctx %>/teacher?classId=<%= id(c.get("id")) %>" class="<%= id(c.get("id")) == cid ? "on" : "" %>"><%= Html.esc(c.get("name")) %></a>
    <% } %>
  </nav>
</header>

<main>
<% if (flash != null) { %><p class="flash" role="status"><%= Html.esc(flash) %></p><% } %>

<% if (current == null) { %>
  <section class="card">
    <h2>Create your first class</h2>
    <p class="empty">A class holds your students, subjects, marks, attendance, deadlines, notices and events.</p>
    <form class="add" method="post" action="<%= ctx %>/teacher">
      <%= hid("action", "createClass") %>
      <input type="text" name="name" placeholder="For example: Class 10 A" maxlength="60" required aria-label="Class name">
      <button class="btn2" type="submit">Create class</button>
    </form>
  </section>
<% } else { %>

  <div class="stats">
    <div class="stat"><b><%= students.size() %></b><span>Students</span></div>
    <div class="stat"><b><%= subjects.size() %></b><span>Subjects</span></div>
    <div class="stat"><b><%= deadlines.size() %></b><span>Deadlines coming up</span></div>
    <div class="stat"><b><%= events.size() %></b><span>Upcoming events</span></div>
  </div>

  <div class="grid">

    <section class="card" id="students">
      <h2>Students in <%= Html.esc(current.get("name")) %></h2>
      <% if (students.isEmpty()) { %><p class="empty">No students in this class yet.</p><% } %>
      <% for (Map<String, Object> s : students) { %>
      <div class="row">
        <div class="grow"><strong><%= Html.esc(s.get("fullName")) %></strong><small><%= Html.esc(s.get("username")) %></small></div>
        <%= remove(ctx, cid, "removeStudent", "username", String.valueOf(s.get("username"))) %>
      </div>
      <% } %>
      <form class="add" method="post" action="<%= ctx %>/teacher">
        <%= hid("action", "addStudent") %><%= hid("classId", cid) %>
        <% if (unassigned.isEmpty()) { %>
          <p class="empty">No students are waiting. Students appear here after they sign up and aren't in a class.</p>
        <% } else { %>
          <select name="username" aria-label="Student to add" required>
            <% for (Map<String, Object> u : unassigned) { %>
              <option value="<%= Html.esc(u.get("username")) %>"><%= Html.esc(u.get("fullName")) %> (<%= Html.esc(u.get("username")) %>)</option>
            <% } %>
          </select>
          <button class="btn2" type="submit">Add to class</button>
        <% } %>
      </form>
    </section>

    <section class="card" id="subjects">
      <h2>Subjects</h2>
      <% if (subjects.isEmpty()) { %><p class="empty">No subjects yet.</p><% } %>
      <% for (Map<String, Object> s : subjects) { %>
      <div class="row">
        <div class="grow"><strong><%= Html.esc(s.get("name")) %></strong><small><%= Html.esc(s.get("code")) %> &middot; <%= Html.esc(s.get("credits")) %> credits</small></div>
        <%= remove(ctx, cid, "delete", "type", "subject", "id", String.valueOf(s.get("id"))) %>
      </div>
      <% } %>
      <form class="add" method="post" action="<%= ctx %>/teacher">
        <%= hid("action", "addSubject") %><%= hid("classId", cid) %>
        <div class="two">
          <input type="text" name="code" placeholder="Code, e.g. MA201" maxlength="12" required aria-label="Subject code">
          <input type="number" name="credits" value="3" min="1" max="10" required aria-label="Credits">
        </div>
        <input type="text" name="name" placeholder="Subject name" maxlength="60" required aria-label="Subject name">
        <button class="btn2" type="submit">Add subject</button>
      </form>
    </section>

    <section class="card wide" id="results">
      <h2>Marks and attendance</h2>
      <% if (subject == null) { %>
        <p class="empty">Add a subject first, then enter marks and attendance for it here.</p>
      <% } else { %>
        <div class="chips" aria-label="Choose a subject">
          <% for (Map<String, Object> s : subjects) { %>
            <a href="<%= ctx %>/teacher?classId=<%= cid %>&subjectId=<%= id(s.get("id")) %>#results" class="<%= id(s.get("id")) == sid ? "on" : "" %>"><%= Html.esc(s.get("name")) %></a>
          <% } %>
        </div>
        <% if (results.isEmpty()) { %>
          <p class="empty">Add students to the class to enter their marks.</p>
        <% } else { %>
        <form method="post" action="<%= ctx %>/teacher">
          <%= hid("action", "saveResults") %><%= hid("classId", cid) %><%= hid("subjectId", sid) %>
          <div class="scroll">
          <table class="tbl">
            <thead><tr><th>Student</th><th>Marks (0-100)</th><th>Classes attended</th><th>Classes held</th></tr></thead>
            <tbody>
            <% for (Map<String, Object> r : results) { String u = Html.esc(r.get("username")); %>
              <tr>
                <td><strong><%= Html.esc(r.get("fullName")) %></strong></td>
                <td><input type="number" name="marks_<%= u %>" min="0" max="100" value="<%= Html.esc(r.get("marks")) %>" aria-label="Marks for <%= Html.esc(r.get("fullName")) %>"></td>
                <td><input type="number" name="att_<%= u %>" min="0" value="<%= Html.esc(r.get("attended")) %>" aria-label="Classes attended by <%= Html.esc(r.get("fullName")) %>"></td>
                <td><input type="number" name="held_<%= u %>" min="0" value="<%= Html.esc(r.get("held")) %>" aria-label="Classes held for <%= Html.esc(r.get("fullName")) %>"></td>
              </tr>
            <% } %>
            </tbody>
          </table>
          </div>
          <p style="margin-top:14px"><button class="btn2" type="submit">Save marks and attendance</button></p>
        </form>
        <% } %>
      <% } %>
    </section>

    <section class="card" id="deadlines">
      <h2>Deadlines</h2>
      <% if (deadlines.isEmpty()) { %><p class="empty">No upcoming deadlines.</p><% } %>
      <% for (Map<String, Object> d : deadlines) { LocalDate dt = day(d.get("dueDate")); %>
      <div class="row">
        <div class="grow"><strong><%= Html.esc(d.get("title")) %></strong><small><%= d.get("code") == null ? "General" : Html.esc(d.get("code")) %> &middot; <%= dt.format(fmt) %></small></div>
        <%= remove(ctx, cid, "delete", "type", "deadline", "id", String.valueOf(d.get("id"))) %>
      </div>
      <% } %>
      <form class="add" method="post" action="<%= ctx %>/teacher">
        <%= hid("action", "addDeadline") %><%= hid("classId", cid) %>
        <input type="text" name="title" placeholder="What is due?" maxlength="120" required aria-label="Deadline title">
        <div class="two">
          <select name="deadlineSubject" aria-label="Subject">
            <option value="">No subject</option>
            <% for (Map<String, Object> s : subjects) { %><option value="<%= id(s.get("id")) %>"><%= Html.esc(s.get("name")) %></option><% } %>
          </select>
          <input type="date" name="date" min="<%= today %>" required aria-label="Due date">
        </div>
        <button class="btn2" type="submit">Add deadline</button>
      </form>
    </section>

    <section class="card" id="events">
      <h2>Events</h2>
      <% if (events.isEmpty()) { %><p class="empty">No upcoming events.</p><% } %>
      <% for (Map<String, Object> e : events) { LocalDate dt = day(e.get("eventDate")); %>
      <div class="row">
        <div class="date"><%= dt.getDayOfMonth() %><small><%= dt.format(DateTimeFormatter.ofPattern("MMM", Locale.ENGLISH)) %></small></div>
        <div class="grow"><strong><%= Html.esc(e.get("title")) %></strong><small><%= Html.esc(e.get("place")) %></small></div>
        <%= remove(ctx, cid, "delete", "type", "event", "id", String.valueOf(e.get("id"))) %>
      </div>
      <% } %>
      <form class="add" method="post" action="<%= ctx %>/teacher">
        <%= hid("action", "addEvent") %><%= hid("classId", cid) %>
        <input type="text" name="title" placeholder="Event name" maxlength="120" required aria-label="Event name">
        <div class="two">
          <input type="text" name="place" placeholder="Place" maxlength="80" aria-label="Place">
          <input type="date" name="date" min="<%= today %>" required aria-label="Event date">
        </div>
        <button class="btn2" type="submit">Add event</button>
      </form>
    </section>

    <section class="card wide" id="notices">
      <h2>Notices</h2>
      <% if (notices.isEmpty()) { %><p class="empty">No notices yet.</p><% } %>
      <% for (Map<String, Object> n : notices) { %>
      <div class="row">
        <div class="grow"><strong><%= Html.esc(n.get("title")) %></strong><small><%= Html.esc(n.get("body")) %></small></div>
        <span class="pill"><%= ((java.sql.Timestamp) n.get("createdAt")).toLocalDateTime().toLocalDate().format(fmt) %></span>
        <%= remove(ctx, cid, "delete", "type", "notice", "id", String.valueOf(n.get("id"))) %>
      </div>
      <% } %>
      <form class="add" method="post" action="<%= ctx %>/teacher">
        <%= hid("action", "addNotice") %><%= hid("classId", cid) %>
        <input type="text" name="title" placeholder="Notice title" maxlength="120" required aria-label="Notice title">
        <textarea name="body" rows="3" maxlength="500" placeholder="Message (optional)" aria-label="Notice message"></textarea>
        <button class="btn2" type="submit">Post notice</button>
      </form>
    </section>

    <section class="card" id="new-class">
      <h2>Another class</h2>
      <form class="add" method="post" action="<%= ctx %>/teacher" style="margin-top:0;padding-top:0;border-top:0">
        <%= hid("action", "createClass") %>
        <input type="text" name="name" placeholder="For example: Class 10 B" maxlength="60" required aria-label="New class name">
        <button class="btn2" type="submit">Create class</button>
      </form>
    </section>

  </div>
<% } %>
</main>

<footer>Student Management System</footer>
</body>
</html>
