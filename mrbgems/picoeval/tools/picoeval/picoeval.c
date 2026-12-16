/*
** picoeval.c - the picoeval command
*/

#include <stdio.h>
#include <stdlib.h>

#include <mruby.h>
#include <mruby/array.h>

int
main(int argc, char **argv)
{
  mrb_state *mrb = mrb_open();
  if (!mrb) {
    fputs("picoeval: cannot open the VM\n", stderr);
    return EXIT_FAILURE;
  }

  /* The arguments of the command, as an Array of String. */
  mrb_value args = mrb_ary_new_capa(mrb, argc - 1);
  for (int i = 1; i < argc; i++) {
    mrb_ary_push(mrb, args, mrb_str_new_cstr(mrb, argv[i]));
  }

  /* Picoeval.run is written in Ruby (mrblib/picoeval.rb). */
  struct RClass *picoeval = mrb_module_get(mrb, "Picoeval");
  mrb_value status = mrb_funcall(mrb, mrb_obj_value(picoeval), "run", 1, args);

  int code = EXIT_FAILURE;
  if (mrb->exc) {
    mrb_print_error(mrb);
  }
  else if (mrb_integer_p(status)) {
    code = (int)mrb_integer(status);
  }

  mrb_close(mrb);
  return code;
}
