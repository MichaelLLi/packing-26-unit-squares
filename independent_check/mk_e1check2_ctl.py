"""Builds e1check2_ctl.cpp from e1check2.cpp: a control variant in which a tree with H leaves can be traced
(--trace POSES).  A traced family that is still in the region of a node when an H leaf closes it is counted;
nothing is written.  The leaf-domain files in chk_e1 are produced by e1check2, not by this variant."""
import io, os
HERE = os.path.dirname(os.path.abspath(__file__))
s = io.open(os.path.join(HERE, 'e1check2.cpp'), encoding='utf-8', newline='').read().replace('\r\n', '\n')


def rep(a, b):
    global s
    assert s.count(a) == 1, (a[:60], s.count(a))
    s = s.replace(a, b)


rep("static FILE* g_leafout = nullptr;",
    "static long g_tr_hlive = 0, g_tr_hindex = -1;          // control variant: H leaves that contain the traced family\n"
    "static FILE* g_leafout = nullptr;")
rep("        } else if (t[0] == \"H\" && g_leafout) {\n"
    "            if (t.size() != 1) rej(\"line \" + std::to_string(ln) + \": leaf H takes no argument\");\n"
    "            if (c.tr.on) rej(\"line \" + std::to_string(ln) + \": a tree with H leaves cannot be traced\");\n"
    "            write_hleaf(c);                                 // the leaf is NOT checked here\n",
    "        } else if (t[0] == \"H\" && (g_leafout || c.tr.on)) {\n"
    "            if (t.size() != 1) rej(\"line \" + std::to_string(ln) + \": leaf H takes no argument\");\n"
    "            if (c.tr.on) { if (c.tr.live) { g_tr_hlive++; g_tr_hindex = c.st.hleaves; } }\n"
    "            else write_hleaf(c);                            // the leaf is NOT checked here\n")
rep("        snprintf(buf, sizeof buf, \"TRACE %s U=%s tree=%s cuts=%ld removed_piece_contained_pose=%ld violations=%ld %s%s\", path.c_str(), us.c_str(),\n"
    "                 complete ? \"complete\" : \"stopped\", c.st.cuts, c.tr.checked, c.tr.hits, c.tr.first.c_str(), complete ? \"\" : (\" [stopped: \" + why + \"]\").c_str());",
    "        snprintf(buf, sizeof buf, \"TRACE %s U=%s tree=%s cuts=%ld splits=%ld leaves=%ld hleaves=%ld removed_piece_contained_pose=%ld violations=%ld hleaves_with_traced_family=%ld last_such_hleaf=%ld %s%s\", path.c_str(), us.c_str(),\n"
    "                 complete ? \"complete\" : \"stopped\", c.st.cuts, c.st.splits, c.st.leaves, c.st.hleaves, c.tr.checked, c.tr.hits, g_tr_hlive, g_tr_hindex, c.tr.first.c_str(), complete ? \"\" : (\" [stopped: \" + why + \"]\").c_str());")
io.open(os.path.join(HERE, 'e1check2_ctl.cpp'), 'w', encoding='utf-8', newline='\n').write(s)
print('e1check2_ctl.cpp written')
