# -- Grupo Acciones de lenguajes --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>m";
      group = "Acciones de lenguajes";
      icon = {
        icon = " ";
        color = "orange";
      };
    }
    {
      __unkeyed-1 = "<leader>mf";
      group = "Flutter";
    }
    {
      __unkeyed-1 = "<leader>mfh";
      __unkeyed-2 = "<cmd>FlutterHotReload<CR>";
      desc = "Ejecutar el hot reload";
    }
    {
      __unkeyed-1 = "<leader>mfr";
      __unkeyed-2 = "<cmd>FlutterRun<CR>";
      desc = "Correr la aplicación";
    }
    {
      __unkeyed-1 = "<leader>mfs";
      __unkeyed-2 = "<cmd>FlutterVSplit<CR>";
      desc = "Split?";
    }
    {
      __unkeyed-1 = "<leader>mg";
      group = "Go";
    }
    {
      __unkeyed-1 = "<leader>mgc";
      __unkeyed-2 = "<cmd>GoCmt<CR>";
      desc = "Comentar!";
    }
    {
      __unkeyed-1 = "<leader>mge";
      __unkeyed-2 = "<cmd>GoIfErr<CR>";
      desc = "If err != Zzz";
    }
    {
      __unkeyed-1 = "<leader>mgi";
      __unkeyed-2 = "<cmd>GoImpl";
      desc = "Implementar.interfaz(struct)";
    }
    {
      __unkeyed-1 = "<leader>mgt";
      __unkeyed-2 = "<cmd>GoModTidy<CR>";
      desc = "Limpia las librerias";
    }
    {
      __unkeyed-1 = "<leader>ml";
      group = "LaTeX";
    }
    {
      __unkeyed-1 = "<leader>mlc";
      __unkeyed-2 = ":VimtexCompile<CR>";
      desc = "Compilar y ver el documento LaTeX";
    }
    {
      __unkeyed-1 = "<leader>mlp";
      __unkeyed-2 = "<cmd>lua require('nabla').popup({border = 'rounded'})<CR>";
      desc = "Vista previa de la expresion";
    }
    {
      __unkeyed-1 = "<leader>mm";
      group = "Markdown";
    }
    {
      __unkeyed-1 = "<leader>mmp";
      __unkeyed-2 = ":MarkdownPreview<CR>";
      desc = "Ver vista previa del documento";
    }
    {
      __unkeyed-1 = "<leader>mms";
      __unkeyed-2 = ":MarkdownPreviewStop<CR>";
      desc = "Parar la vista previa";
    }
    {
      __unkeyed-1 = "<leader>mmP";
      __unkeyed-2 = ":MarpToggle<CR>";
      desc = "Presentar con Marp";
    }
    {
      __unkeyed-1 = "<leader>mmS";
      __unkeyed-2 = ":MarpStatus<CR>";
      desc = "Estado sobre Marp";
    }
    {
      __unkeyed-1 = "<leader>mn";
      group = "Neorg";
    }
    {
      __unkeyed-1 = "<leader>mnE";
      __unkeyed-2 = ":Neorg export to-file<CR>";
      desc = "Exportar a Markdown";
    }
    {
      __unkeyed-1 = "<leader>mna";
      __unkeyed-2 = ":e ~/org/norg/agenda.norg<CR>";
      desc = "Abrir agenda";
    }
    {
      __unkeyed-1 = "<leader>mne";
      __unkeyed-2 = ":Neorg keybind all core.gtd.base.edit<CR>";
      desc = "Editar tareas";
    }
    {
      __unkeyed-1 = "<leader>mni";
      __unkeyed-2 = ":Neorg inject-metadata<CR>";
      desc = "Poner metadatos";
    }
    {
      __unkeyed-1 = "<leader>mnr";
      __unkeyed-2 = ":Neorg keybind all core.gtd.base.capture<CR>";
      desc = "Registrar tarea";
    }
    {
      __unkeyed-1 = "<leader>mnv";
      __unkeyed-2 = ":Neorg keybind all core.gtd.base.views<CR>";
      desc = "Ver tareas";
    }
    {
      __unkeyed-1 = "<leader>mr";
      group = "Rust";
    }
    {
      __unkeyed-1 = "<leader>mrf";
      __unkeyed-2 = "<cmd>lua require('crates').show_features_popup()<CR>";
      desc = "Ver los features";
    }
    {
      __unkeyed-1 = "<leader>mrl";
      __unkeyed-2 = "<cmd>lua require('crates').show_popup()<CR>";
      desc = "Ver mejor los crates";
    }
  ];
}
