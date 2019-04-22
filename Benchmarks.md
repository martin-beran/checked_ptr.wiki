# Benchmarks

## Benchmark Program

From benchmark program source
[examples/benchmark.cpp](../blob/master/examples/benchmark.cpp), several executables
`benchmark_*` are built. Each executable uses a different method of
synchronizing access to a shared pointer.

Script [examples/run_benchmark.sh](../blob/master/examples/run_benchmark.sh) is used to
invoke the benchmark programs with various values of parameters: the benchmark
executable, a list of numbers of threads, the number of iterations, and a list
of numbers of read iterations per a write iteration.

## Results

Raw result files for all benchmark executables:
* [benchmark_checked_raw_ptr_mutex.out](benchmarks/benchmark_checked_raw_ptr_mutex.out) – using `checked_shared_ptr::get_raw` (does not modify reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex 
* [benchmark_checked_raw_ptr.out](benchmarks/benchmark_checked_raw_ptr.out) – using `checked_shared_ptr::get_raw` (does not modify reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_checked_shared_ptr_mutex.out](benchmarks/benchmark_checked_shared_ptr_mutex.out) – using `checked_shared_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex
* [benchmark_checked_shared_ptr.out](benchmarks/benchmark_checked_shared_ptr.out) – using `checked_shared_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_checked_weak_ptr_mutex.out](benchmarks/benchmark_checked_weak_ptr_mutex.out) – using `checked_weak_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex
* [benchmark_checked_weak_ptr.out](benchmarks/benchmark_checked_weak_ptr.out) – using `checked_weak_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_shared_mutex_ptr.out](benchmarks/benchmark_shared_mutex_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by a `mutex`
* [benchmark_shared_ptr.out](benchmarks/benchmark_shared_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by `atomic_{load,store}_explicit`
* [benchmark_shared_rwlock_ptr.out](benchmarks/benchmark_shared_rwlock_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by a `shared_mutex`

Results in [GNU Octave](https://www.gnu.org/software/octave/) format, which can be loaded into Octave variables by the `load benchmark.octave` command: [benchmark.octave](benchmarks/benchmark.octave)