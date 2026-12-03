defmodule Acronym.V2 do
  @doc """
  Generate an acronym from a string.
  "This is a string" => "TIAS"
  """
  @spec abbreviate(String.t()) :: String.t()
  def abbreviate(string), do: string |> collect_initials(true, "")

  defp collect_initials(<<>>, _at_word_start?, acronym), do: acronym
  defp collect_initials(<<separator, unread::binary>>, _at_word_start?, acronym)
       when separator in [?\s, ?-, ?_],
       do: collect_initials(unread, true, acronym)
  defp collect_initials(<<initial, unread::binary>>, true, acronym) when initial in ?A..?Z,
    do: collect_initials(unread, false, <<acronym::binary, initial>>)

  defp collect_initials(<<initial, unread::binary>>, true, acronym) when initial in ?a..?z,
    do: collect_initials(unread, false, <<acronym::binary, initial - 32>>)
  defp collect_initials(<<_skipped, unread::binary>>, at_word_start?, acronym),
    do: collect_initials(unread, at_word_start?, acronym)
end

defmodule Acronym.V3 do
  # letter domain, executes def_fun with each uppercase / lowercase pair from the latin alphabet
  for_all_letters = fn def_fun -> Enum.each(?A..?Z, &def_fun.(&1, ?a + (&1 - ?A))) end

  @doc """
  Generate an acronym from a string.
  "This is a string" => "TIAS"
  """
  @spec abbreviate(String.t()) :: String.t()
  def abbreviate(string) when is_binary(string), do: acronym(string)

  defp acronym(input, acronym \\ <<>>)

  # take very first letter (acronym is still empty)
  for_all_letters.(fn uppercase, lowercase ->
    defp acronym(<<unquote(uppercase), input::binary>>, <<>>), do: acronym(input, <<unquote(uppercase)>>)
    defp acronym(<<unquote(lowercase), input::binary>>, <<>>), do: acronym(input, <<unquote(uppercase)>>)
  end)

  # ignore next letter in word
  for_all_letters.(fn uppercase, lowercase ->
    defp acronym(<<unquote(uppercase), input::binary>>, acronym), do: acronym(input, acronym)
    defp acronym(<<unquote(lowercase), input::binary>>, acronym), do: acronym(input, acronym)
  end)

  #treat an apostrophe as part of the word although it is not a letter
  defp acronym(<<?', input::binary>>, acronym), do: acronym(input, acronym)

  # take first letter following a non letter
  for_all_letters.(fn uppercase, lowercase ->
    defp acronym(<<_non_letter, unquote(uppercase), input::binary>>, acronym), do: acronym(input, acronym <> <<unquote(uppercase)>>)
    defp acronym(<<_non_letter, unquote(lowercase), input::binary>>, acronym), do: acronym(input, acronym <> <<unquote(uppercase)>>)
  end)

  # ignore all non letters
  defp acronym(<<_non_letter, input::binary>>, acronym), do: acronym(input, acronym)

  # acronym ready on empty input
  defp acronym(<<>>, acronym), do: acronym

end

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end
# test_fun = fn m, f, args -> apply(m, f, args) end

tests = %{
    "Acronym.V1" => fn input -> test_fun.(Acronym, :abbreviate, input) end,
    "Acronym.V2" => fn input -> test_fun.(Acronym.V2, :abbreviate, input) end,
    "Acronym.V3" => fn input -> test_fun.(Acronym.V3, :abbreviate, input) end
}

lorem = """
Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed mattis felis in velit fringilla, eget pretium ex fermentum. Ut a metus nec diam semper porttitor in tempus sem. Maecenas dolor mauris, fringilla ac imperdiet vel, tristique aliquet diam. Sed pharetra vel elit semper lacinia. Mauris pretium massa et ante interdum, in venenatis nisl malesuada. Nam nec condimentum orci. Fusce ipsum elit, feugiat id erat faucibus, luctus pharetra sapien. Ut sodales libero libero, nec placerat augue vulputate et. Duis euismod augue id erat volutpat suscipit. Fusce imperdiet, sem vel hendrerit scelerisque, libero ligula gravida ipsum, a laoreet mauris nunc at lacus. Suspendisse elementum facilisis dui, eu interdum felis. Nunc sed maximus ligula, eget blandit augue. Sed semper arcu sed justo hendrerit bibendum. Sed eleifend sollicitudin mi, id vulputate leo tempus vitae.
Etiam feugiat libero eget odio accumsan mattis. Nullam vitae laoreet elit. Ut venenatis ut est non rhoncus. Ut tempor, ipsum et maximus eleifend, massa metus tempor metus, sit amet accumsan ex tellus consectetur eros. Aliquam finibus sem eget mauris feugiat tincidunt. Pellentesque non turpis erat. Lorem ipsum dolor sit amet, consectetur adipiscing elit.
Fusce rutrum posuere justo aliquam hendrerit. Vivamus elementum pellentesque felis, ut fringilla ex condimentum eget. Sed consectetur, arcu et aliquam tempor, dui mi fringilla nulla, vitae vestibulum odio lectus eu erat. Fusce fringilla, velit vitae auctor pretium, augue diam pharetra neque, quis ultricies nunc mi at mi. Nunc consectetur interdum ante, non bibendum nibh porta vel. Vestibulum elementum ipsum id erat malesuada efficitur. Aenean ullamcorper, est non ullamcorper euismod, tellus sapien consequat felis, vel egestas elit lectus vel dolor. Aenean lobortis elit eget nibh vestibulum, quis sagittis ipsum convallis. Cras ac augue dictum metus lacinia faucibus sit amet sed risus. Duis dapibus neque vitae tincidunt convallis. Nam a sapien lacus.
Etiam tincidunt feugiat porta. In blandit arcu sit amet est molestie, ac malesuada sapien feugiat. Ut a nisl ut neque aliquet pellentesque. Morbi accumsan lorem ut velit mattis, vel ullamcorper dui ullamcorper. Donec ornare dapibus lectus, in dapibus libero congue vel. Quisque et venenatis metus. Phasellus nec risus eget justo pulvinar egestas. Quisque rhoncus est at massa iaculis accumsan.
Duis elit turpis, posuere feugiat porttitor sed, suscipit vitae arcu. Donec in tempus elit. Proin semper luctus erat porttitor lobortis. Donec vitae tempus sapien, eu bibendum sem. Aenean vitae sem in ex gravida interdum. Fusce ut mi eros. Curabitur neque ipsum, luctus at orci non, tempus finibus nulla. Nam porta pretium ex, non sodales leo aliquet ut. In molestie placerat dui et rhoncus.
"""
inputs = %{
  "case1" => ["Rolling On The Floor Laughing"],
  "case2" => ["Rolling On The Floor Laughing So Hard That My Dogs Came Over And Licked Me"],
  "case3" => [lorem]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
