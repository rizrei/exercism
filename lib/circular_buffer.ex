defmodule CircularBuffer do
  defmodule Buffer do
    @enforce_keys [:capacity]
    defstruct [:capacity, size: 0, queue: :queue.new()]

    defguardp is_valid_capacity(capacity) when is_integer(capacity) and capacity > 0

    @type t :: %__MODULE__{
            capacity: pos_integer(),
            size: non_neg_integer(),
            queue: :queue.queue(term())
          }

    @spec new(term()) :: {:ok, t()} | {:error, :invalid_capacity}
    def new(capacity) when is_valid_capacity(capacity), do: {:ok, %__MODULE__{capacity: capacity}}
    def new(_), do: {:error, :invalid_capacity}

    @spec read(t()) :: {:ok, term(), t()} | {:error, :empty}
    def read(%__MODULE__{size: 0}), do: {:error, :empty}

    def read(%__MODULE__{size: size, queue: queue} = buffer) do
      {{:value, value}, queue} = :queue.out(queue)
      {:ok, value, %{buffer | size: size - 1, queue: queue}}
    end

    @spec write(t(), term()) :: {:ok, t()} | {:error, :full}
    def write(%__MODULE__{capacity: c, size: c}, _item), do: {:error, :full}

    def write(%__MODULE__{size: size, queue: queue} = buffer, item),
      do: {:ok, %{buffer | size: size + 1, queue: :queue.in(item, queue)}}

    @spec overwrite(t(), term()) :: t()
    def overwrite(%__MODULE__{capacity: c, size: c, queue: queue} = buffer, item),
      do: %{buffer | queue: :queue.in(item, :queue.drop(queue))}

    def overwrite(%__MODULE__{} = buffer, item),
      do: buffer |> write(item) |> then(fn {:ok, buffer} -> buffer end)

    @spec clear(t()) :: t()
    def clear(%__MODULE__{} = buffer), do: %{buffer | size: 0, queue: :queue.new()}
  end

  use GenServer

  @moduledoc """
  An API to a stateful process that fills and empties a circular buffer
  """

  @doc """
  Create a new buffer of a given capacity
  """
  @spec new(pos_integer()) :: {:ok, pid()}
  def new(capacity), do: GenServer.start_link(__MODULE__, capacity)

  @doc """
  Read the oldest entry in the buffer, fail if it is empty
  """
  @spec read(pid()) :: {:ok, any()} | {:error, atom()}
  def read(buffer), do: GenServer.call(buffer, :read)

  @doc """
  Write a new item in the buffer, fail if is full
  """
  @spec write(pid(), any()) :: :ok | {:error, atom()}
  def write(buffer, item), do: GenServer.call(buffer, {:write, item})

  @doc """
  Write an item in the buffer, overwrite the oldest entry if it is full
  """
  @spec overwrite(pid(), any()) :: :ok
  def overwrite(buffer, item), do: GenServer.call(buffer, {:overwrite, item})

  @doc """
  Clear the buffer
  """
  @spec clear(pid()) :: :ok
  def clear(buffer), do: GenServer.call(buffer, :clear)

  @impl true
  def init(capacity) do
    case Buffer.new(capacity) do
      {:ok, state} -> {:ok, state}
      {:error, error} -> {:stop, {:error, error}}
    end
  end

  @impl true
  def handle_call(:read, _from, buffer) do
    case Buffer.read(buffer) do
      {:ok, value, buffer} -> {:reply, {:ok, value}, buffer}
      {:error, _} = error -> {:reply, error, buffer}
    end
  end

  def handle_call({:write, item}, _from, buffer) do
    case Buffer.write(buffer, item) do
      {:ok, buffer} -> {:reply, :ok, buffer}
      {:error, _} = error -> {:reply, error, buffer}
    end
  end

  def handle_call({:overwrite, item}, _from, buffer),
    do: {:reply, :ok, Buffer.overwrite(buffer, item)}

  def handle_call(:clear, _from, buffer), do: {:reply, :ok, Buffer.clear(buffer)}
end
