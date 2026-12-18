module output
  use constants
  implicit none
contains

  subroutine header_output(filename, names, unit)
    character(len=*), intent(in) :: filename, names(:)
    integer, intent(out) :: unit
    integer :: ios, i
    open (newunit=unit, file=filename, status='replace', action='write', iostat=ios)
    if (ios /= 0) then
      print '(2a)', 'Error: cannot open output file ', trim(filename)
      stop 1
    end if
    write (unit, '(a,*(1x,a))') '# time', (trim(names(i)), i = 1, size(names))
  end subroutine header_output