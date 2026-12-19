program test_read
  use constants
  use input_module
  implicit none
  character(len=name_length), allocatable :: names(:)
  real(dp), allocatable :: mass(:), pos(:,:), vel(:,:)
  real(dp) :: dt
  integer :: nsteps, nbodies, k, m, i
  call read_input('tests/test.txt', nbodies, names, mass, pos, vel, dt, nsteps, k, m)
  print *, 'dt =', dt, ' nsteps =', nsteps, ' nbodies =', nbodies, ' k =', k, ' m =', m
  do i = 1, nbodies
    print *, trim(names(i)), mass(i), pos(:,i), vel(:,i)
  end do
end program test_read
